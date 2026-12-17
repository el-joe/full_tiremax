<?php

namespace Tests\Feature\Srs;

use App\Events\OrderPlaced;
use App\Livewire\Admin\Branches\BranchManager;
use App\Livewire\Admin\Offers\OfferManager;
use App\Livewire\Admin\Orders\OrderManager;
use App\Livewire\Admin\Products\ProductForm;
use App\Livewire\Admin\Products\ProductManager;
use App\Livewire\Admin\Reports\ReportManager;
use App\Livewire\Admin\WhatsappTemplates\WhatsappTemplateManager;
use App\Models\Admin;
use App\Models\AuditLog;
use App\Models\Branch;
use App\Models\Customer;
use App\Models\Favorite;
use App\Models\Fitment;
use App\Models\Offer;
use App\Models\Order;
use App\Models\Product;
use App\Models\Setting;
use App\Models\Vehicle;
use App\Models\VehicleMake;
use App\Models\VehicleModel;
use App\Services\DaftraOrderSyncService;
use App\Services\FitmentImporter;
use App\Support\WhatsappSettings;
use Database\Seeders\RolePermissionSeeder;
use Database\Seeders\WhatsappTemplateSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Livewire\Livewire;
use Tests\Feature\Admin\ActingAsAdmin;
use Tests\TestCase;

class AdminAndIntegrationsTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    private function setting(string $group, string $key, ?string $value, string $cast = 'string'): void
    {
        $s = Setting::firstOrCreate(['group' => $group, 'key' => $key], ['cast' => $cast, 'is_translatable' => false]);
        foreach (['ar', 'en'] as $l) {
            $s->translateOrNew($l)->value = $value;
        }
        $s->save();
    }

    private function camry(): Vehicle
    {
        $make = VehicleMake::create(['is_active' => true, 'slug' => 'toyota', 'ar' => ['name' => 'تويوتا'], 'en' => ['name' => 'Toyota']]);
        $model = VehicleModel::create(['vehicle_make_id' => $make->id, 'slug' => 'camry', 'is_active' => true, 'ar' => ['name' => 'كامري'], 'en' => ['name' => 'Camry']]);

        return Vehicle::create(['vehicle_model_id' => $model->id, 'year_from' => 2018, 'year_to' => 2024, 'is_active' => true]);
    }

    public function test_fitment_import_matches_arabic_names_and_reports_bad_rows(): void
    {
        $v = $this->camry();
        $p = Product::factory()->create(['sku' => 'ABC-1']);
        $file = tempnam(sys_get_temp_dir(), 'fit') . '.csv';
        file_put_contents($file, "الشركة,الموديل,من سنة,إلى سنة,SKU,النوع\nتويوتا,كامري,2019,2022,abc-1,أصلي\nToyota,Camry,2010,2012,ABC-1,\nToyota,Camry,,,NOPE,\n");
        $importer = new FitmentImporter();
        $plan = $importer->plan($file);

        $this->assertSame([3, 4], array_keys($plan['errors'])); // no such years, no such product
        $this->assertSame(['created' => 1, 'updated' => 0], $importer->apply($plan['rows']));
        $this->assertSame(['created' => 0, 'updated' => 1], $importer->apply($plan['rows']));
        $this->assertTrue(Fitment::sole()->is_oem);
        unlink($file);

        $this->getJson("/api/v1/products?vehicle_id={$v->id}")->assertJsonPath('meta.pagination.total', 1);
        Fitment::query()->update(['year_from' => 2000, 'year_to' => 2005, 'is_oem' => false]);
        $this->getJson("/api/v1/products?vehicle_id={$v->id}")->assertJsonPath('meta.pagination.total', 0);
        $this->assertSame($p->id, Fitment::sole()->product_id);
    }

    public function test_storefront_filters_and_hidden_marketing_numbers(): void
    {
        $quiet = Product::factory()->create(['type' => 'tire', 'stock' => 5, 'virtual_sales_count' => 90, 'show_sales_count' => false, 'expert_rating' => 4.5]);
        $quiet->tireSpec()->updateOrCreate([], ['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 16, 'usage_type' => 'winter', 'speed_rating' => 'V', 'noise_db' => 68]);
        $loud = Product::factory()->create(['type' => 'tire', 'stock' => 0]);
        $loud->tireSpec()->updateOrCreate([], ['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 16, 'usage_type' => 'summer', 'speed_rating' => 'H', 'noise_db' => 75]);
        Customer::factory()->create()->reviews()->create(['product_id' => $quiet->id, 'rating' => 5, 'type' => 'customer', 'is_approved' => true]);

        foreach (['usage_type=winter', 'speed_rating=V', 'max_noise=70', 'in_stock=1', 'min_rating=4'] as $filter) {
            $this->getJson("/api/v1/products?$filter")->assertJsonPath('meta.pagination.total', 1)->assertJsonPath('data.0.id', $quiet->id);
        }
        $this->getJson("/api/v1/products/{$quiet->id}")->assertJsonPath('data.sales_count', 0)->assertJsonPath('data.expert_rating', 4.5);
    }

    public function test_cost_and_stock_need_their_own_permission(): void
    {
        $p = Product::factory()->create(['type' => 'battery', 'cost' => 777, 'stock' => 5]);
        $this->actingAsAdmin(['products.view', 'products.update']);
        Livewire::test(ProductForm::class, ['productId' => $p->id])->assertSet('form.cost', null)->assertDontSee('777')
            ->call('save')->assertHasErrors('form.battery.ampere_hour')->set('form.battery.ampere_hour', 70)
            ->set('form.cost', 1)->set('form.stock', 99)->set('form.show_views_count', false)->call('save')->assertHasNoErrors();
        $p->refresh();
        $this->assertEquals([777, 5, false], [(float) $p->cost, $p->stock, $p->show_views_count]);
    }

    public function test_admin_edits_are_audited_without_leaking_secrets(): void
    {
        $p = Product::factory()->create(['is_active' => true]);
        $this->setting('daftra', 'api_key', 'old');
        $this->assertSame(0, AuditLog::count()); // nothing without a signed-in admin

        $admin = $this->actingAsAdmin(['products.view', 'products.update', 'products.delete']);
        Livewire::test(ProductManager::class)->call('toggleActive', $p->id);
        $log = AuditLog::sole();
        $this->assertSame(['product.updated', $admin->id, $p->id], [$log->action, $log->admin_id, $log->subject_id]);

        $this->setting('daftra', 'api_key', 'super-secret-value');
        $this->assertStringNotContainsString('super-secret-value', AuditLog::all()->toJson());
        $this->assertGreaterThan(1, AuditLog::count());
    }

    public function test_offer_targets_holidays_and_tracking_are_saved_from_the_panel(): void
    {
        $this->actingAsAdmin(['offers.view', 'offers.create', 'branches.view', 'branches.update', 'orders.view', 'orders.update']);
        $p = Product::factory()->create();
        Livewire::test(OfferManager::class)->call('openCreate')
            ->set('form.code', 'X1')->set('form.discount_type', 'percent')->set('form.discount_value', 10)->set('form.products', [$p->id])
            ->set('form.translations.ar.title', 'ع')->set('form.translations.en.title', 'o')->call('save')->assertHasNoErrors();
        $this->assertSame([$p->id], Offer::sole()->products->modelKeys());

        $branch = Branch::factory()->create();
        $day = now()->addDays(5)->toDateString();
        Livewire::test(BranchManager::class)->call('edit', $branch->id)->set('newClosedDate', $day)->call('addClosedDate')->call('save')->assertHasNoErrors();
        $this->assertSame([$day], $branch->fresh()->closed_dates);

        $o = Order::factory()->create(['type' => 'delivery']);
        Livewire::test(OrderManager::class)->call('view', $o->id)->set('trackingNumber', 'T-9')->set('shippingCompany', 'Aramex')->call('saveTracking');
        $this->assertSame(['T-9', 'Aramex'], [$o->fresh()->tracking_number, $o->fresh()->shipping_company]);

        $cash = Order::factory()->create(['payment_method' => 'cod', 'payment_status' => 'pending', 'status' => Order::STATUS_DELIVERED]);
        Livewire::test(OrderManager::class)->call('view', $cash->id)->assertSee(__('messages.admin.cod'))->call('markPaid', $cash->id);
        $this->assertSame('paid', $cash->fresh()->payment_status);
    }

    public function test_switching_follow_ups_on_starts_from_today(): void
    {
        $this->seed(WhatsappTemplateSeeder::class);
        $this->actingAsAdmin(['whatsapp.view', 'whatsapp.update', 'whatsapp.create', 'whatsapp.delete']);
        Livewire::test(WhatsappTemplateManager::class)->set('enabled', true)->call('saveAutomation')->call('addFollowUp')->assertHasNoErrors();
        $this->assertSame(now()->toDateString(), WhatsappSettings::get('followups_since'));
        $this->assertDatabaseHas('whatsapp_templates', ['trigger_after_days' => 30, 'is_active' => false]);
    }

    public function test_alerts_reach_only_admins_allowed_to_see_the_order(): void
    {
        $this->seed(RolePermissionSeeder::class);
        [$sales, $content] = [Admin::factory()->create(), Admin::factory()->create()];
        $sales->assignRole('sales');
        $content->assignRole('content-manager');

        OrderPlaced::dispatch(Order::factory()->create());

        $this->assertSame([1, 0], [$sales->notifications()->count(), $content->notifications()->count()]);
        $this->assertSame('new_order', $sales->notifications()->first()->data['type']);
    }

    public function test_reports_open_for_every_tab_and_hide_money_without_permission(): void
    {
        Order::factory()->create(['total' => 123456, 'placed_at' => now(), 'status' => 'completed']);
        $this->actingAsAdmin(['reports.view']);
        Livewire::test(ReportManager::class)->assertDontSee('123,456')->set('tab', 'revenue')->assertDontSee('123,456');
        $this->actingAsAdmin(['reports.view', 'reports.financial']);
        foreach (ReportManager::TABS as $tab) {
            Livewire::test(ReportManager::class)->set('tab', $tab)->assertOk()->call('export')->assertFileDownloaded();
        }
        Livewire::test(ReportManager::class)->set('tab', 'revenue')->assertSee('123,456');
    }

    public function test_channel_switch_in_the_settings_screen_really_switches_it(): void
    {
        $this->actingAsAdmin(['settings.view', 'settings.update']);
        $id = Setting::where('group', 'notifications')->where('key', 'whatsapp_enabled')->value('id');
        Livewire::test(\App\Livewire\Admin\Settings\SettingManager::class)->set("form.$id.value", false)->call('saveGroup', 'notifications');
        $this->assertFalse(\App\Support\NotificationSettings::whatsappEnabled());
    }

    private function daftra(): void
    {
        $this->setting('daftra', 'daftra_enabled', '1', 'bool');
        $this->setting('daftra', 'api_url', 'https://x.daftra.com/api2');
        $this->setting('daftra', 'api_key', 'k');
    }

    public function test_daftra_invoice_goes_to_the_right_client_with_the_documented_fields(): void
    {
        $this->daftra();
        Http::fake([
            '*/clients?*' => Http::response(['data' => [['Client' => ['id' => 1, 'phone1' => '07799999999', 'email' => 'other@x.iq']]]]),
            '*/clients' => Http::response(['code' => 202, 'result' => 'successful', 'id' => 55]),
            '*/invoices/900' => Http::response(['data' => ['Invoice' => ['id' => 900, 'client_id' => 55, 'invoice_pdf_url' => 'https://x.daftra.com/i.pdf', 'invoice_html_url' => 'https://x.daftra.com/i']]]),
            '*/invoices' => Http::response(['code' => 202, 'result' => 'successful', 'id' => 900]),
        ]);
        $o = Order::factory()->create(['customer_id' => null, 'customer_phone' => '07701234567', 'customer_email' => null, 'discount' => 5000, 'shipping_fee' => 3000]);
        $p = Product::factory()->create();
        $o->items()->create(['product_id' => $p->id, 'product_name' => 'T', 'product_sku' => 'S', 'quantity' => 4, 'unit_price' => 1000, 'total' => 4000]);

        OrderPlaced::dispatch($o); // also proves the listener is registered once

        $invoices = Http::recorded(fn ($r) => $r->method() === 'POST' && str_ends_with($r->url(), '/invoices'));
        $this->assertCount(1, $invoices);
        $body = $invoices->first()[0]->data();
        $this->assertSame(55, $body['Invoice']['client_id']); // the fuzzy match with another phone was not reused
        $this->assertEquals([5000, 3000, $o->reference], [$body['Invoice']['discount_amount'], $body['Invoice']['shipping_amount'], $body['Invoice']['po_number']]);
        $this->assertSame(4, $body['InvoiceItem'][0]['quantity']);
        $this->assertSame('https://x.daftra.com/i.pdf', $o->fresh()->invoiceUrl());
    }

    public function test_daftra_switch_in_settings_stops_everything(): void
    {
        $this->daftra();
        $this->actingAsAdmin(['settings.view', 'settings.update', 'orders.view', 'orders.update', 'daftra_logs.view']);
        $id = Setting::where('key', 'daftra_enabled')->value('id');
        Livewire::test(\App\Livewire\Admin\Settings\SettingManager::class, ['tab' => 'daftra'])
            ->assertSee(__('messages.admin.setting_keys.daftra_enabled'))
            ->set("form.$id.value", false)->call('saveGroup', 'daftra');
        Http::fake();

        OrderPlaced::dispatch($o = Order::factory()->create(['status' => 'confirmed']));
        foreach (['daftra:push-orders', 'daftra:pull-invoices', 'daftra:sync-products'] as $command) {
            $this->artisan($command)->assertFailed();
        }
        Livewire::test(OrderManager::class)->call('syncToDaftra', $o->id);
        Http::assertNothingSent();
        $this->assertNull($o->fresh()->daftra_invoice_id);
    }

    public function test_invoices_created_in_daftra_become_orders_once(): void
    {
        $this->daftra();
        $known = Order::factory()->create(['daftra_invoice_id' => '10', 'payment_status' => 'pending']);
        Http::fake(['*/invoices*' => Http::response(['pagination' => ['page' => 1, 'page_count' => 1], 'data' => [
            ['Invoice' => ['id' => 10, 'summary_total' => 100, 'summary_unpaid' => 0]],
            ['Invoice' => ['id' => 11, 'date' => now()->toDateString(), 'client_business_name' => 'حسن', 'summary_total' => 200, 'summary_unpaid' => 200, 'Client' => ['phone1' => '07712345678'], 'InvoiceItem' => [['item' => 'إطار', 'quantity' => 2, 'unit_price' => 100, 'subtotal' => 200]]]],
            ['Invoice' => ['id' => 12, 'draft' => true]],
        ]])]);
        $service = app(DaftraOrderSyncService::class);
        $this->assertSame(['imported' => 1, 'updated' => 1], $service->pullInvoices());
        $this->assertSame(['imported' => 0, 'updated' => 2], $service->pullInvoices());
        $this->assertSame('paid', $known->fresh()->payment_status);
        $o = Order::where('daftra_invoice_id', '11')->sole();
        $this->assertSame(['daftra', 'completed', 1], [$o->source, $o->status, $o->items()->count()]);
    }

    public function test_webhook_is_signed_and_off_by_default(): void
    {
        Http::fake();
        OrderPlaced::dispatch(Order::factory()->create());
        Http::assertNothingSent();

        $this->setting('webhook', 'webhook_enabled', '1', 'bool');
        $this->setting('webhook', 'webhook_url', 'https://hook.example/x');
        $this->setting('webhook', 'webhook_secret', 's');
        OrderPlaced::dispatch($o = Order::factory()->create());
        Http::assertSent(fn ($r) => $r->url() === 'https://hook.example/x' && $r['data']['reference'] === $o->reference
            && $r->header('X-TireMax-Signature')[0] === 'sha256=' . hash_hmac('sha256', $r->body(), 's'));
    }

    public function test_price_drop_and_offer_notices_are_sent_once(): void
    {
        $c = Customer::factory()->create(['is_active' => true]);
        $p = Product::factory()->create(['price' => 100000, 'sale_price' => null, 'is_active' => true]);
        Favorite::create(['customer_id' => $c->id, 'product_id' => $p->id, 'last_price' => 100000]);
        Offer::create(['code' => 'N', 'discount_type' => 'percent', 'discount_value' => 5, 'is_active' => true, 'notify_customers' => true, 'ar' => ['title' => 'خصم'], 'en' => ['title' => 'Sale']]);
        $p->update(['sale_price' => 80000]);

        $this->artisan('customers:offer-alerts');
        $this->artisan('customers:offer-alerts');
        $this->assertEqualsCanonicalizing(['price_drop', 'offer_available'], $c->notifications->pluck('data.type')->all());
        $body = \App\Support\NotificationPresenter::present($c->notifications->firstWhere('data.type', 'price_drop')->data, 'ar')['body'];
        $this->assertStringContainsString('80,000', $body);
    }
}
