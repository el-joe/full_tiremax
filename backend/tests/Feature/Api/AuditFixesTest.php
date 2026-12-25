<?php

namespace Tests\Feature\Api;

use App\Models\Product;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Regression guards for the IT CAN audit (ITC-WQA-2026-1211). */
class AuditFixesTest extends TestCase
{
    use RefreshDatabase;

    /** C-01, then client 2026-12-25: a product without a real price is listed as "ask about the price", never with an amount, never sold. */
    public function test_unpriced_products_ask_for_the_price_and_are_unsellable(): void
    {
        $ok = Product::factory()->create(['stock' => 5]);
        $soldOut = Product::factory()->create(['stock' => 0]);
        $unpriced = [
            Product::factory()->create(['price' => 0, 'stock' => 5]),
            Product::factory()->create(['sale_price' => 0, 'stock' => 5]),
            Product::factory()->create(['price' => 0.01, 'stock' => 5]), // would render as "0 د.ع"
            Product::factory()->create(['price' => 215, 'sale_price' => 70, 'stock' => 5]),
        ];

        $rows = collect($this->getJson('/api/v1/products?per_page=50')->assertOk()->json('data'))->keyBy('id');
        $this->assertFalse($rows[$ok->id]['ask_price']);
        foreach ($unpriced as $p) {
            $this->assertTrue($rows[$p->id]['ask_price']);
            $this->assertEquals(0, $rows[$p->id]['price']);
            $this->assertEquals(0, $rows[$p->id]['effective_price']);
            $this->assertNull($rows[$p->id]['sale_price']);
        }
        // what can be bought comes first, then in stock without a price, then sold out
        $this->assertSame($ok->id, $rows->keys()->first());
        $this->assertSame($soldOut->id, $rows->keys()->last());

        $this->getJson("/api/v1/products/{$unpriced[0]->id}")->assertOk()->assertJsonPath('data.ask_price', true);
        $this->postJson('/api/v1/cart/items', ['product_id' => $unpriced[0]->id, 'quantity' => 1], ['X-Guest-Token' => 'audit-guest-token-0123456789'])->assertStatus(404);
    }

    public function test_same_size_tyres_in_stock_lead_the_related_list(): void
    {
        $size = ['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 16];
        $p = Product::factory()->create(['stock' => 0]);
        $p->tireSpec()->create($size);
        $other = Product::factory()->create(['brand_id' => $p->brand_id, 'stock' => 5, 'price' => 50000]); // same brand, other size
        $other->tireSpec()->create(['width' => 195] + $size);
        $gone = Product::factory()->create(['brand_id' => $p->brand_id, 'stock' => 0, 'price' => 40000]);
        $gone->tireSpec()->create($size);
        $same = Product::factory()->create(['stock' => 5, 'price' => 90000]); // another brand
        $same->tireSpec()->create($size);

        $this->getJson("/api/v1/products/{$p->id}/related")->assertOk()
            ->assertJsonPath('data.0.id', $same->id)->assertJsonPath('data.0.tire_spec.width', 205);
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
