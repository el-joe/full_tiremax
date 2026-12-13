<?php

namespace Tests\Feature\Api;

use App\Models\Product;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Regression guards for the IT CAN audit (ITC-WQA-2026-1211). */
class AuditFixesTest extends TestCase
{
    use RefreshDatabase;

    public function test_zero_priced_products_are_hidden_and_unsellable(): void // C-01
    {
        $ok = Product::factory()->create();
        $zero = Product::factory()->create(['price' => 0]);
        $zeroSale = Product::factory()->create(['sale_price' => 0]);
        $placeholder = Product::factory()->create(['price' => 0.01]); // renders as "0 د.ع"
        $testPrice = Product::factory()->create(['price' => 215, 'sale_price' => 70]);

        $ids = collect($this->getJson('/api/v1/products')->assertOk()->json('data'))->pluck('id');
        $this->assertTrue($ids->contains($ok->id));
        $this->assertFalse($ids->contains($zero->id));
        $this->assertFalse($ids->contains($zeroSale->id));
        $this->assertFalse($ids->contains($placeholder->id));
        $this->assertFalse($ids->contains($testPrice->id));

        $this->getJson("/api/v1/products/{$zero->id}")->assertNotFound();
        $this->postJson('/api/v1/cart/items', ['product_id' => $zero->id, 'quantity' => 1], ['X-Guest-Token' => 'audit-guest-token-0123456789'])->assertStatus(404);
    }

    public function test_pages_never_repeat_products(): void // C-05
    {
        Product::factory()->count(20)->create(['sort_order' => 0]);
        $a = collect($this->getJson('/api/v1/products?per_page=7&page=1')->json('data'))->pluck('id');
        $b = collect($this->getJson('/api/v1/products?per_page=7&page=2')->json('data'))->pluck('id');
        $c = collect($this->getJson('/api/v1/products?per_page=7&page=3')->json('data'))->pluck('id');
        $this->assertCount(20, $a->merge($b)->merge($c)->unique());
    }

    public function test_search_matches_brand_and_category_words(): void // H-02
    {
        $battery = Product::factory()->create(['type' => 'battery']);
        $tire = Product::factory()->create(['type' => 'tire']);
        $ids = collect($this->getJson('/api/v1/products?search=' . urlencode('بطاريات'))->json('data'))->pluck('id');
        $this->assertTrue($ids->contains($battery->id));
        $this->assertFalse($ids->contains($tire->id));

        $brandName = $tire->brand->translate('ar')->name ?? $tire->brand->name;
        $ids = collect($this->getJson('/api/v1/products?search=' . urlencode($brandName))->json('data'))->pluck('id');
        $this->assertTrue($ids->contains($tire->id));
    }

    public function test_brand_only_names_get_pattern_and_size(): void // M-11
    {
        $p = Product::factory()->create(['ar' => ['name' => 'ماركة', 'pattern_name' => 'T005'], 'en' => ['name' => 'Brand', 'pattern_name' => 'T005']]);
        $p->tireSpec()->create(['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 16]);
        $name = $this->getJson("/api/v1/products/{$p->id}", ['Accept-Language' => 'ar'])->assertOk()->json('data.name');
        $this->assertStringContainsString('T005', $name);
        $this->assertStringContainsString('205/55', $name);
    }

    public function test_per_product_card_strips_are_exposed(): void // chat 2026-12-13
    {
        $p = Product::factory()->create(['ar' => ['name' => 'إطار', 'promo_red' => 'نصف السعر'], 'en' => ['name' => 'Tire', 'promo_red' => 'Half price']]);
        $this->getJson("/api/v1/products/{$p->id}", ['Accept-Language' => 'ar'])->assertOk()
            ->assertJsonPath('data.promo_red', 'نصف السعر')->assertJsonPath('data.promo_yellow', null);
    }
}
