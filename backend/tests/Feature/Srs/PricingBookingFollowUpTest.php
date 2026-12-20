<?php

namespace Tests\Feature\Srs;

use App\Models\AutomationSetting;
use App\Models\Branch;
use App\Models\BranchSchedule;
use App\Models\Cart;
use App\Models\Customer;
use App\Models\FlashSale;
use App\Models\Governorate;
use App\Models\Offer;
use App\Models\Order;
use App\Models\PaymentGateway;
use App\Models\Product;
use App\Models\Service;
use App\Models\WhatsappLog;
use App\Models\WhatsappTemplate;
use App\Services\CartService;
use App\Services\FollowUpService;
use App\Services\WhatsappGateway;
use App\Support\WhatsappSettings;
use Database\Seeders\WhatsappTemplateSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Feature\Api\ApiTestHelpers;
use Tests\TestCase;

class PricingBookingFollowUpTest extends TestCase
{
    use ApiTestHelpers, RefreshDatabase;

    public function test_flash_sale_price_is_what_the_customer_pays(): void
    {
        PaymentGateway::create(['name' => 'cod', 'display_name' => 'COD', 'driver' => 'cod', 'is_active' => true, 'settings' => [], 'credentials' => []]);
        $g = $this->guest();
        $p = Product::factory()->create(['price' => 100000]);
        $this->postJson('/api/v1/cart/items', ['product_id' => $p->id, 'quantity' => 2], $g)->assertJsonPath('data.subtotal', 200000);

        // the sale starts after the item is already in the cart
        $sale = FlashSale::create(['title' => 'F', 'discount_percent' => 25, 'starts_at' => now()->subHour(), 'ends_at' => now()->addHour(), 'is_active' => true]);
        $sale->products()->attach($p);

        $this->getJson("/api/v1/products/{$p->id}")->assertJsonPath('data.effective_price', 75000);
        $this->getJson('/api/v1/cart', $g)->assertJsonPath('data.subtotal', 150000);
        $this->postJson('/api/v1/orders', ['type' => 'basra', 'branch_id' => Branch::factory()->create()->id, 'customer_name' => 'G', 'customer_phone' => '07701234567'], $g)
            ->assertCreated()->assertJsonPath('data.subtotal', 150000)->assertJsonPath('data.total', 160000); // + fitting for 2 tyres
    }

    public function test_offer_targeting_limits_products_governorates_and_customers(): void
    {
        $cart = app(CartService::class);
        $in = Product::factory()->create();
        $out = Product::factory()->create();
        $gov = Governorate::create(['code' => 'BGD', 'is_basra' => false, 'shipping_fee' => 0, 'ar' => ['name' => 'بغداد'], 'en' => ['name' => 'Baghdad']]);
        $c = Customer::factory()->create();
        $offer = Offer::create(['code' => 'T', 'discount_type' => 'percent', 'discount_value' => 10, 'is_active' => true]);
        $offer->products()->attach($in);

        // only the targeted line is discounted
        $this->assertSame(10000.0, $cart->computeOffer('T', [$in->id => 100000, $out->id => 50000], null, null)['discount']);
        $this->assertRefused(fn () => $cart->computeOffer('T', [$out->id => 50000], null, null));

        $offer->governorates()->attach($gov);
        $this->assertRefused(fn () => $cart->computeOffer('T', [$in->id => 100000], null, null));
        $this->assertSame(10000.0, $cart->computeOffer('T', [$in->id => 100000], null, $gov->id)['discount']);

        $offer->customers()->attach($c);
        $this->assertRefused(fn () => $cart->computeOffer('T', [$in->id => 100000], null, $gov->id));
        $this->assertSame(10000.0, $cart->computeOffer('T', [$in->id => 100000], $c->id, $gov->id)['discount']);
    }

    private function assertRefused(callable $fn): void
    {
        try {
            $fn();
        } catch (\Illuminate\Http\Exceptions\HttpResponseException|\Symfony\Component\HttpKernel\Exception\HttpExceptionInterface) {
            $this->addToAssertionCount(1);

            return;
        }
        $this->fail('The offer should have been refused.');
    }

    public function test_booking_slots_respect_duration_hours_capacity_and_holidays(): void
    {
        $day = now()->addDays(3)->startOfDay();
        $branch = Branch::factory()->create();
        BranchSchedule::updateOrCreate(['branch_id' => $branch->id, 'day_of_week' => $day->dayOfWeek], ['opens_at' => '09:00', 'closes_at' => '12:00', 'capacity' => 1, 'is_closed' => false]);
        $service = Service::factory()->create(['duration_minutes' => 60]);
        $url = "/api/v1/bookings/branch/{$branch->id}/slots?date={$day->toDateString()}&service_id={$service->id}";
        $book = fn (string $time) => $this->postJson('/api/v1/bookings', ['branch_id' => $branch->id, 'service_id' => $service->id, 'scheduled_at' => $day->toDateString() . " $time", 'customer_name' => 'G', 'customer_phone' => '07701234567'], $this->guest());

        $this->assertSame('11:00', collect($this->getJson($url)->json('data'))->last()['time']); // a 60-minute job cannot start at 11:30
        $book('11:30')->assertStatus(400);
        $book('08:00')->assertStatus(400);
        $book('10:00')->assertCreated();

        $free = collect($this->getJson($url)->json('data'))->where('available', true)->pluck('time')->all();
        $this->assertSame(['09:00', '11:00'], $free); // 09:30 and 10:30 overlap the 10:00 job

        $branch->update(['closed_dates' => [$day->toDateString()]]);
        $this->getJson($url)->assertJsonPath('data', []);
        $book('09:00')->assertStatus(400);
    }

    private function followUps(): FollowUpService
    {
        $this->seed(WhatsappTemplateSeeder::class);
        $this->mock(WhatsappGateway::class, function ($m) {
            $m->shouldReceive('isConnected')->andReturn(true);
            $m->shouldReceive('send')->andReturn(['id' => 'x']);
        });
        WhatsappSettings::set('followups_enabled', 1);

        return app(FollowUpService::class);
    }

    private function delivered(int $daysAgo, array $attrs = [], string $type = 'tire'): Order
    {
        $o = Order::factory()->create($attrs + ['status' => 'delivered', 'delivered_at' => now()->subDays($daysAgo)->subHour()]);
        $p = Product::factory()->create(['type' => $type]);
        $o->items()->create(['product_id' => $p->id, 'product_name' => $p->name, 'product_sku' => $p->sku, 'quantity' => 4, 'unit_price' => 1000, 'total' => 4000]);

        return $o;
    }

    public function test_follow_ups_go_once_to_delivered_orders_that_match_the_audience(): void
    {
        $service = $this->followUps();
        $due = $this->delivered(90);
        $this->delivered(90, type: 'battery');                    // balancing is for tyres only
        $this->delivered(90, ['status' => 'refunded']);
        $this->delivered(120);                                    // older than the grace window: never a late blast
        $optedOut = $this->delivered(90);
        AutomationSetting::toggleFor($optedOut->customer_phone);

        $this->assertSame(1, $service->sendDue());
        $log = WhatsappLog::sole();
        $this->assertSame([$due->id, 'seasonal_tire_reminder', 'sent'], [$log->order_id, $log->template_key, $log->status]);
        $this->assertStringNotContainsString('{{', $log->body);
        $this->assertSame(0, $service->sendDue()); // never twice
    }

    public function test_follow_ups_are_off_by_default_and_ignore_deliveries_before_the_start_date(): void
    {
        $service = $this->followUps();
        $this->delivered(3);

        WhatsappSettings::set('followups_since', now()->toDateString());
        $this->assertSame(0, $service->sendDue());
        WhatsappSettings::set('followups_since', '');
        WhatsappSettings::set('followups_enabled', 0);
        $this->assertSame(0, $service->sendDue());
        WhatsappSettings::set('followups_enabled', 1);
        WhatsappTemplate::where('key', 'review_request')->update(['order_type' => 'delivery']); // the order is a Basra one
        $this->assertSame(0, $service->sendDue());
    }

    public function test_abandoned_cart_is_reminded_once(): void
    {
        $service = $this->followUps();
        $cart = Cart::create(['customer_id' => Customer::factory()->create()->id]);
        $item = $cart->items()->create(['product_id' => Product::factory()->create()->id, 'quantity' => 1, 'unit_price' => 100000]);

        $this->assertSame(0, $service->sendAbandonedCarts()); // still fresh
        $item->newQuery()->whereKey($item->id)->update(['updated_at' => now()->subDays(2)]);
        $this->assertSame(1, $service->sendAbandonedCarts());
        $this->assertSame(0, $service->sendAbandonedCarts());
    }

    public function test_review_and_invoice_links_need_the_signed_token(): void
    {
        $o = $this->delivered(3, ['customer_id' => null, 'is_guest' => true, 'customer_name' => 'علي']);
        $url = "/api/v1/order-reviews/{$o->reference}";
        $body = ['product_id' => $o->items()->value('product_id'), 'rating' => 5, 'comment' => 'ممتاز'];

        $this->getJson("$url?t=wrong")->assertNotFound();
        $this->postJson($url, $body + ['t' => 'wrong'])->assertNotFound();
        $this->getJson("$url?t={$o->publicToken()}")->assertOk()->assertJsonPath('data.items.0.reviewed', false);
        $this->postJson($url, $body + ['t' => $o->publicToken()])->assertCreated();
        $this->postJson($url, $body + ['t' => $o->publicToken()])->assertStatus(400);
        $this->assertDatabaseHas('reviews', ['order_id' => $o->id, 'author_name' => 'علي', 'is_approved' => null]);

        $this->get("/invoice/{$o->reference}/nope")->assertNotFound();
        $this->get($o->invoiceUrl())->assertOk()->assertSee($o->reference);
    }

    public function test_daftra_test_endpoint_is_gone(): void
    {
        $this->getJson('/api/daftra-test')->assertNotFound();
    }
}
