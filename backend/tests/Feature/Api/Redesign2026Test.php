<?php

namespace Tests\Feature\Api;

use App\Models\Booking;
use App\Models\Branch;
use App\Models\BranchSchedule;
use App\Models\Cart;
use App\Models\Customer;
use App\Models\Governorate;
use App\Models\Offer;
use App\Models\Order;
use App\Models\PaymentGateway;
use App\Models\Product;
use App\Models\ProductAlert;
use App\Models\Review;
use App\Models\Service;
use App\Models\Setting;
use App\Models\TireSpec;
use App\Models\WhatsappLog;
use App\Services\FollowUpService;
use App\Services\WhatsappGateway;
use App\Support\WhatsappSettings;
use Database\Seeders\WhatsappTemplateSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

/** Store redesign 2026-12 (REDESIGN_2026-12_PLAN.md, section 5). */
class Redesign2026Test extends TestCase
{
    use ApiTestHelpers, RefreshDatabase;

    private const PHONE = '07701234567';

    protected function setUp(): void
    {
        parent::setUp();
        PaymentGateway::create(['name' => 'cod', 'display_name' => 'COD', 'driver' => 'cod', 'is_active' => true, 'settings' => [], 'credentials' => []]);
    }

    private function setting(string $key, string $value): void
    {
        $setting = Setting::where('key', $key)->firstOrFail();
        foreach (['ar', 'en'] as $locale) {
            $setting->translateOrNew($locale)->value = $value;
        }
        $setting->save();
    }

    private function add(Product $p, int $qty, array $headers): void
    {
        $this->postJson('/api/v1/cart/items', ['product_id' => $p->id, 'quantity' => $qty], $headers)->assertSuccessful();
    }

    private function pickup(array $extra = [], ?string $phone = null): array
    {
        return $extra + ['type' => 'basra', 'branch_id' => Branch::factory()->create()->id, 'customer_name' => 'Ali', 'customer_phone' => $phone ?? self::PHONE];
    }

    private function whatsapp(): FollowUpService
    {
        $this->seed(WhatsappTemplateSeeder::class);
        $this->mock(WhatsappGateway::class, function ($m) {
            $m->shouldReceive('isConnected')->andReturn(true);
            $m->shouldReceive('send')->andReturn(['id' => 'x']);
        });
        WhatsappSettings::set('followups_enabled', 1);

        return app(FollowUpService::class);
    }

    public function test_welcome_offer_is_for_the_first_order_of_a_guest_device_or_phone(): void
    {
        $this->getJson('/api/v1/offers/welcome', $this->guest())->assertOk()->assertJsonPath('data', null);

        Offer::create(['code' => 'MAX5', 'discount_type' => 'percent', 'discount_value' => 5, 'is_active' => true, 'first_order_only' => true, 'ar' => ['title' => 'أول طلب'], 'en' => ['title' => 'First order']]);
        $this->setting('welcome_offer_code', 'MAX5');
        $p = Product::factory()->create(['price' => 100000]);

        $this->getJson('/api/v1/offers/welcome')->assertJsonPath('data.code', 'MAX5')->assertJsonPath('data.discount_percent', 5)->assertJsonPath('data.eligible', true);
        $this->add($p, 4, $this->guest());
        $this->postJson('/api/v1/cart/apply-offer', ['code' => 'MAX5'], $this->guest())->assertOk()->assertJsonPath('data.discount', 20000);
        $first = $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => 'MAX5']), $this->guest())->assertCreated()->assertJsonPath('data.discount', 20000);

        // same device: refused in the cart and at checkout
        $this->getJson('/api/v1/offers/welcome', $this->guest())->assertJsonPath('data.eligible', false);
        $this->add($p, 1, $this->guest());
        $this->postJson('/api/v1/cart/apply-offer', ['code' => 'MAX5'], $this->guest())->assertStatus(400)->assertJsonPath('message', __('messages.offer_first_order_only'));
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => 'MAX5']), $this->guest())->assertStatus(400);

        // another device, same phone: the cart cannot know yet, checkout refuses
        $other = $this->guest('other-device-token-0123456789');
        $this->add($p, 1, $other);
        $this->postJson('/api/v1/cart/apply-offer', ['code' => 'MAX5'], $other)->assertOk();
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => 'MAX5']), $other)->assertStatus(400)->assertJsonPath('message', __('messages.offer_first_order_only'));
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => 'MAX5'], '07809999999'), $other)->assertCreated();

        // a cancelled order does not count
        Order::whereKey($first->json('data.id'))->update(['status' => Order::STATUS_CANCELLED]);
        $this->getJson('/api/v1/offers/welcome', $this->guest())->assertJsonPath('data.eligible', true);
        $this->assertSame('الخصم لأول طلب فقط', __('messages.offer_first_order_only', [], 'ar'));
    }

    public function test_branch_pickup_books_the_slot_and_charges_fitting_per_tyre(): void
    {
        $at = now()->addDays(2)->setTime(10, 0);
        $branch = Branch::factory()->create();
        BranchSchedule::updateOrCreate(['branch_id' => $branch->id, 'day_of_week' => $at->dayOfWeek], ['opens_at' => '09:00', 'closes_at' => '12:00', 'capacity' => 1, 'is_closed' => false]);
        Service::factory()->create(['slug' => 'tire-installation']);
        $tire = Product::factory()->create(['price' => 100000, 'stock' => 20]);
        $battery = Product::factory()->battery()->create(['price' => 50000]);
        $order = fn (array $extra = []) => $this->postJson('/api/v1/orders', $extra + ['type' => 'basra', 'branch_id' => $branch->id, 'customer_name' => 'Ali', 'customer_phone' => self::PHONE], $this->guest());

        // closed hour: nothing is created and the stock stays
        $this->add($tire, 2, $this->guest());
        $order(['booking_at' => $at->copy()->setTime(20, 0)->toDateTimeString()])->assertStatus(400)->assertJsonPath('message', __('messages.branch_closed'));
        $order(['booking_at' => now()->subDay()->toDateTimeString()])->assertStatus(422);
        $this->assertSame(0, Order::count());
        $this->assertSame(20, $tire->fresh()->stock);

        // 2 tyres: 2 × 5000, a client-sent fee is ignored
        $res = $order(['booking_at' => $at->toDateTimeString(), 'installation_fee' => 1])->assertCreated()
            ->assertJsonPath('data.installation_fee', 10000)->assertJsonPath('data.shipping_fee', 0)->assertJsonPath('data.total', 210000)
            ->assertJsonPath('data.booking.scheduled_at', $at->toIso8601String());
        $booking = Booking::firstOrFail();
        $this->assertSame($res->json('data.id'), $booking->order_id);
        $this->assertSame($branch->id, $booking->branch_id);

        // the slot is now full (capacity 1)
        $this->add($tire, 1, $this->guest());
        $order(['booking_at' => $at->toDateTimeString()])->assertStatus(400)->assertJsonPath('message', __('messages.slot_full'));

        // a full set and an order without tyres are fitted for free; the admin sets the fee
        $this->add($tire, 3, $this->guest());
        $order()->assertCreated()->assertJsonPath('data.installation_fee', 0)->assertJsonPath('data.booking', null);
        $this->add($battery, 1, $this->guest());
        $order()->assertCreated()->assertJsonPath('data.installation_fee', 0);
        $this->setting('installation_fee_per_tire', '7000');
        $this->add($tire, 1, $this->guest());
        $order()->assertCreated()->assertJsonPath('data.installation_fee', 7000);

        // delivery: shipping only, never both
        $gov = Governorate::create(['code' => 'BGD', 'is_basra' => false, 'shipping_fee' => 8000, 'ar' => ['name' => 'بغداد'], 'en' => ['name' => 'Baghdad']]);
        $this->add($tire, 2, $this->guest());
        $this->postJson('/api/v1/orders', ['type' => 'delivery', 'governorate_id' => $gov->id, 'shipping_address' => 'x', 'booking_at' => $at->toDateTimeString(), 'customer_name' => 'Ali', 'customer_phone' => self::PHONE], $this->guest())
            ->assertCreated()->assertJsonPath('data.installation_fee', 0)->assertJsonPath('data.shipping_fee', 8000)->assertJsonPath('data.total', 208000);
        $this->assertSame(1, Booking::count());
        $this->getJson('/api/v1/settings/public')->assertJsonPath('data.installation_fee_per_tire', 7000);
    }

    public function test_every_order_issues_a_single_use_coupon_for_the_same_buyer(): void
    {
        $p = Product::factory()->create(['price' => 100000]);
        $this->add($p, 4, $this->guest());
        $res = $this->postJson('/api/v1/orders', $this->pickup(), $this->guest())->assertCreated()->assertJsonPath('data.next_order_coupon.discount_percent', 5);
        $code = $res->json('data.next_order_coupon.code');
        $this->assertMatchesRegularExpression('/^TM-[A-Z0-9]{6}$/', $code);
        $this->assertTrue(now()->addDays(30)->isSameDay($res->json('data.next_order_coupon.expires_at')));
        $this->getJson('/api/v1/orders/' . $res->json('data.reference'), $this->guest())->assertJsonPath('data.next_order_coupon.code', $code);
        $this->assertFalse(Offer::where('code', $code)->firstOrFail()->first_order_only);

        // someone else's phone cannot spend it
        $other = $this->guest('other-device-token-0123456789');
        $this->add($p, 4, $other);
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => $code], '07809999999'), $other)->assertStatus(400)->assertJsonPath('message', __('messages.offer_not_for_you'));
        // the buyer can, once, from any device
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => $code]), $other)->assertCreated()->assertJsonPath('data.discount', 20000);
        $this->add($p, 4, $other);
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => $code]), $other)->assertStatus(400);

        // a customer's coupon is bound to the account; cancelling the order withdraws an unused coupon
        $c = Customer::factory()->create();
        $this->add($p, 4, $this->bearer($c));
        $mine = $this->postJson('/api/v1/orders', $this->pickup(), $this->bearer($c))->assertCreated();
        $offer = Offer::where('code', $mine->json('data.next_order_coupon.code'))->firstOrFail();
        $this->assertSame([$c->id], $offer->customers->modelKeys());
        $this->postJson('/api/v1/orders/' . $mine->json('data.id') . '/cancel', [], $this->bearer($c))->assertSuccessful()->assertJsonPath('data.next_order_coupon', null);
        $this->assertFalse($offer->fresh()->is_active);
    }

    public function test_product_alerts_are_private_unique_and_sent_once(): void
    {
        $followUps = $this->whatsapp();
        $p = Product::factory()->create(['price' => 100000, 'stock' => 0]);
        $g = $this->guest();

        $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'stock'])->assertStatus(401);
        $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'stock'], $g)->assertStatus(422); // a guest must leave a phone
        $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'stock', 'phone' => '12345'], $g)->assertStatus(422);
        $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'sale', 'phone' => self::PHONE], $g)->assertStatus(422);

        $stock = $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'stock', 'phone' => self::PHONE, 'name' => 'Ali'], $g)->assertCreated();
        $this->assertStringNotContainsString('7701234567', $stock->getContent());
        $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'stock', 'phone' => self::PHONE], $g)->assertCreated()->assertJsonPath('data.id', $stock->json('data.id'));
        $price = $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'price', 'phone' => self::PHONE], $g)->assertCreated()->assertJsonPath('data.price_at_subscription', 100000);
        $this->assertSame(2, ProductAlert::count());
        $this->getJson('/api/v1/product-alerts', $g)->assertOk()->assertJsonCount(2, 'data');

        // owner only
        $stranger = $this->guest('other-device-token-0123456789');
        $this->getJson('/api/v1/product-alerts', $stranger)->assertJsonCount(0, 'data');
        $this->deleteJson('/api/v1/product-alerts/' . $stock->json('data.id'), [], $stranger)->assertStatus(404);

        // nothing to say yet; a higher crossed-out price alone is not a price drop
        $this->assertSame(0, $followUps->sendProductAlerts());
        $p->update(['stock' => 5, 'price' => 120000, 'sale_price' => 100000]);
        $this->artisan('whatsapp:product-alerts')->assertSuccessful();
        $log = WhatsappLog::where('template_key', 'product_back_in_stock')->sole();
        $this->assertSame('sent', $log->status);
        $this->assertSame('9647701234567', $log->phone);
        $this->assertSame(0, WhatsappLog::where('template_key', 'product_price_drop')->count());

        $p->update(['sale_price' => 90000]);
        $this->assertSame(1, $followUps->sendProductAlerts());
        $this->assertStringContainsString('90,000', WhatsappLog::where('template_key', 'product_price_drop')->sole()->body);
        $this->assertSame(0, $followUps->sendProductAlerts()); // both closed: never twice
        $this->getJson('/api/v1/product-alerts', $g)->assertJsonCount(0, 'data');

        // a customer uses the account phone and can cancel
        $c = Customer::factory()->create(['phone' => '07801112233']);
        $mine = $this->postJson('/api/v1/product-alerts', ['product_id' => $p->id, 'type' => 'price'], $this->bearer($c))->assertCreated();
        $this->deleteJson('/api/v1/product-alerts/' . $mine->json('data.id'), [], $this->bearer($c))->assertSuccessful();
        $p->update(['sale_price' => 80000]);
        $this->assertSame(0, $followUps->sendProductAlerts());
        $this->assertNotNull($price->json('data.id'));
    }

    public function test_a_failed_alert_is_logged_with_the_reason_and_not_repeated(): void
    {
        $this->seed(WhatsappTemplateSeeder::class);
        $this->mock(WhatsappGateway::class, function ($m) {
            $m->shouldReceive('isConnected')->andReturn(true);
            $m->shouldReceive('send')->andThrow(new \RuntimeException('number not on WhatsApp'));
        });
        $p = Product::factory()->create(['stock' => 3]);
        ProductAlert::create(['product_id' => $p->id, 'type' => 'stock', 'guest_token' => 'guest-token-0123456789abcdef', 'phone' => '9647701234567', 'price_at_subscription' => 100000]);

        app(FollowUpService::class)->sendProductAlerts();
        $log = WhatsappLog::sole();
        $this->assertSame('failed', $log->status);
        $this->assertSame('number not on WhatsApp', $log->response['error']);
        app(FollowUpService::class)->sendProductAlerts();
        $this->assertSame(1, WhatsappLog::count());
    }

    public function test_guest_cart_reminder_needs_consent_stops_after_an_order_and_restores_the_items(): void
    {
        $followUps = $this->whatsapp();
        $g = $this->guest();
        $p = Product::factory()->create(['price' => 100000, 'stock' => 3]);
        $this->add($p, 2, $g);
        $cart = Cart::firstOrFail();
        $age = fn () => $cart->items()->toBase()->update(['updated_at' => now()->subDays(2)]);

        $age();
        $this->assertSame(0, $followUps->sendAbandonedCarts()); // no consent
        $this->putJson('/api/v1/cart/reminder', ['consent' => true, 'phone' => '123'], $g)->assertStatus(422);
        $res = $this->putJson('/api/v1/cart/reminder', ['consent' => true, 'phone' => self::PHONE, 'locale' => 'ar'], $g)->assertOk()->assertJsonPath('data.reminder_consent', true);
        $this->assertStringNotContainsString('7701234567', $res->getContent());

        // an order by the same phone after the cart (even pending, from another device) stops the reminder
        $order = Order::factory()->guest()->create(['customer_phone' => self::PHONE, 'status' => Order::STATUS_PENDING]);
        $this->assertSame(0, $followUps->sendAbandonedCarts());
        $order->forceDelete();

        $this->assertSame(1, $followUps->sendAbandonedCarts());
        $this->assertSame(0, $followUps->sendAbandonedCarts());
        $body = WhatsappLog::where('template_key', 'cart_abandonment')->sole()->body;
        $this->assertStringContainsString("/cart?restore={$cart->id}&t={$cart->restoreToken()}", $body);

        // the link on another device: same product, quantity capped by today's stock
        $p->update(['stock' => 1]);
        $other = $this->guest('other-device-token-0123456789');
        $this->postJson('/api/v1/cart/restore', ['cart_id' => $cart->id, 'token' => 'wrong'], $other)->assertStatus(404);
        $this->postJson('/api/v1/cart/restore', ['cart_id' => $cart->id, 'token' => $cart->restoreToken()], $other)->assertOk()
            ->assertJsonPath('data.items.0.product_id', $p->id)->assertJsonPath('data.items.0.quantity', 1);

        // withdrawing consent forgets the phone
        $this->putJson('/api/v1/cart/reminder', ['consent' => false], $g)->assertOk()->assertJsonPath('data.reminder_consent', false);
        $this->assertNull($cart->fresh()->reminder_phone);
    }

    public function test_service_detail_by_slug(): void
    {
        $s = Service::factory()->create(['slug' => 'wheel-alignment', 'video' => 'services/video/a.mp4', 'video_poster' => 'services/video/a.jpg',
            'ar' => ['name' => 'ضبط الزوايا', 'long_description' => 'شرح مفصل', 'faqs' => [['question' => 'كم المدة؟', 'answer' => '45 دقيقة']]],
            'en' => ['name' => 'Alignment', 'long_description' => 'Details', 'faqs' => []]]);
        Service::factory()->create(['slug' => 'hidden', 'is_active' => false]);

        $this->getJson('/api/v1/services/wheel-alignment', ['Accept-Language' => 'ar'])->assertOk()
            ->assertJsonPath('data.id', $s->id)
            ->assertJsonPath('data.long_description', 'شرح مفصل')
            ->assertJsonPath('data.faqs.0.question', 'كم المدة؟')
            ->assertJsonPath('data.video.url', asset('storage/services/video/a.mp4'))
            ->assertJsonPath('data.video.poster', asset('storage/services/video/a.jpg'));
        $this->getJson('/api/v1/services/hidden')->assertStatus(404);
        $this->getJson('/api/v1/services', ['Accept-Language' => 'ar'])->assertJsonPath('data.0.video.url', asset('storage/services/video/a.mp4'))->assertJsonPath('data.0.faqs.0.answer', '45 دقيقة');
    }

    public function test_review_media_is_validated_stays_pending_and_filters_by_kind(): void
    {
        Storage::fake('public');
        $c = Customer::factory()->create(['name' => 'Ali Hassan']);
        $p = Product::factory()->create(['video' => 'products/video/v.mp4']);
        $order = Order::factory()->create(['customer_id' => $c->id, 'status' => Order::STATUS_DELIVERED]);
        $order->items()->create(['product_id' => $p->id, 'product_name' => 'P', 'product_sku' => 'S', 'quantity' => 1, 'unit_price' => 10, 'total' => 10]);
        $url = "/api/v1/reviews/{$p->id}";

        $this->post($url, ['order_id' => $order->id, 'rating' => 5, 'media' => UploadedFile::fake()->create('x.pdf', 10, 'application/pdf')], $this->bearer($c))->assertStatus(422);
        $this->post($url, ['order_id' => $order->id, 'rating' => 5, 'media' => UploadedFile::fake()->image('big.jpg')->size(5000)], $this->bearer($c))->assertStatus(422);
        $this->post($url, ['order_id' => $order->id, 'rating' => 5, 'comment' => 'ممتاز', 'media' => UploadedFile::fake()->image('tyre.jpg')], $this->bearer($c))
            ->assertCreated()->assertJsonPath('data.kind', 'photo');

        $review = Review::sole();
        Storage::disk('public')->assertExists($review->media);
        $this->getJson($url)->assertJsonCount(0, 'data'); // pending
        $review->update(['is_approved' => true, 'author_name' => 'علي ح.']);
        Review::create(['product_id' => $p->id, 'rating' => 4, 'comment' => 'نص', 'is_approved' => true, 'author_name' => 'زبون']);

        $this->getJson($url)->assertJsonCount(2, 'data');
        $this->getJson("$url?kind=photo")->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.media_url', asset('storage/' . $review->media))
            ->assertJsonPath('data.0.poster_url', null)
            ->assertJsonPath('data.0.author_name', 'علي ح.');
        $this->getJson("$url?kind=text")->assertJsonPath('data.0.kind', 'text')->assertJsonPath('data.0.media_url', null);
        $this->getJson("$url?kind=audio")->assertStatus(422);
        $this->getJson("/api/v1/products/{$p->id}")->assertJsonPath('data.video.url', asset('storage/products/video/v.mp4'))->assertJsonPath('data.video.poster', null);
    }

    public function test_an_old_cart_cannot_buy_a_sold_out_or_price_less_product(): void
    {
        $g = $this->guest();
        $soldOut = Product::factory()->create(['stock' => 2]);
        $this->add($soldOut, 2, $g);
        $soldOut->update(['stock' => 0]);
        $this->postJson('/api/v1/orders', $this->pickup(), $g)->assertStatus(400)->assertJsonPath('message', __('messages.insufficient_stock'));
        $this->postJson('/api/v1/cart/items', ['product_id' => $soldOut->id, 'quantity' => 1], $this->guest('other-device-token-0123456789'))->assertStatus(400);

        $this->deleteJson('/api/v1/cart', [], $g);
        $noPrice = Product::factory()->create(['stock' => 5]);
        $this->add($noPrice, 1, $g);
        $noPrice->update(['price' => 0]);
        $this->postJson('/api/v1/orders', $this->pickup(), $g)->assertStatus(400)->assertJsonPath('message', __('messages.product_unavailable'));
        $this->postJson('/api/v1/cart/items', ['product_id' => $noPrice->id, 'quantity' => 1], $g)->assertStatus(404);

        $this->assertSame(0, Order::count());
        $this->assertSame(5, $noPrice->fresh()->stock);
    }

    public function test_addon_is_sold_from_settings_stays_out_of_the_catalogue_and_is_never_discounted(): void
    {
        $tire = Product::factory()->create(['price' => 100000]);
        $gauge = Product::factory()->create(['type' => Product::TYPE_ACCESSORY, 'price' => 12000, 'stock' => 5, 'ar' => ['name' => 'مقياس ضغط رقمي'], 'en' => ['name' => 'Gauge']]);
        Offer::create(['code' => 'TEN', 'discount_type' => 'percent', 'discount_value' => 10, 'is_active' => true]);

        $this->getJson('/api/v1/settings/public')->assertJsonPath('data.addon_product', null)->assertJsonPath('data.installation_fee_per_tire', 5000);
        $this->setting('addon_product_id', (string) $gauge->id);
        $this->getJson('/api/v1/settings/public', ['Accept-Language' => 'ar'])
            ->assertJsonPath('data.addon_product', ['id' => $gauge->id, 'name' => 'مقياس ضغط رقمي', 'price' => 12000, 'image' => null, 'stock' => 5]);

        $this->assertSame([$tire->id], collect($this->getJson('/api/v1/products')->json('data'))->pluck('id')->all());
        $this->assertNotContains($gauge->id, collect($this->getJson('/api/v1/home')->json('data.top_sellers'))->pluck('id')->all());

        $g = $this->guest();
        $this->add($tire, 4, $g);
        $this->add($gauge, 1, $g);
        $this->postJson('/api/v1/cart/apply-offer', ['code' => 'TEN'], $g)->assertJsonPath('data.subtotal', 412000)->assertJsonPath('data.discount', 40000);
        $this->postJson('/api/v1/orders', $this->pickup(['offer_code' => 'TEN']), $g)->assertCreated()->assertJsonPath('data.total', 372000);

        $gauge->update(['stock' => 0]);
        Setting::where('key', 'addon_product_id')->first()->touch(); // any settings save clears the one-minute cache
        $this->getJson('/api/v1/settings/public')->assertJsonPath('data.addon_product', null);
    }

    public function test_price_sort_uses_the_price_the_customer_pays(): void
    {
        $a = Product::factory()->create(['price' => 300000, 'sale_price' => 90000]);
        $b = Product::factory()->create(['price' => 100000]);
        $c = Product::factory()->create(['price' => 200000]);
        $ids = fn (string $dir) => collect($this->getJson("/api/v1/products?sort=price&direction=$dir")->json('data'))->pluck('id')->all();

        $this->assertSame([$a->id, $b->id, $c->id], $ids('asc'));
        $this->assertSame([$c->id, $b->id, $a->id], $ids('desc'));
    }

    public function test_load_index_and_speed_rating_are_stored_clean(): void
    {
        $p = Product::factory()->create();
        $spec = $p->tireSpec()->create(['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 16, 'load_index' => '94V', 'speed_rating' => '220']);
        $this->assertSame(['94', null], [$spec->fresh()->load_index, $spec->fresh()->speed_rating]);
        $spec->update(['load_index' => 91, 'speed_rating' => 'v']);
        $this->assertSame(['91', 'V'], [$spec->fresh()->load_index, $spec->fresh()->speed_rating]);
        $this->assertNull(TireSpec::cleanLoadIndex('abc'));
    }
}
