<?php

namespace Tests\Feature\Admin;

use App\Livewire\Admin\Brands\BrandManager;
use App\Models\Brand;
use App\Services\PublicSettings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class StorefrontMediaTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    public function test_admin_uploads_brand_logo_and_card_banner_and_api_exposes_them(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['brands.view', 'brands.create', 'brands.update']);

        Livewire::test(BrandManager::class)
            ->call('openCreate')
            ->set('form.translations.ar.name', 'أطلس')
            ->set('form.translations.en.name', 'Atlas')
            ->set('logoFile', UploadedFile::fake()->image('logo.png', 200, 80))
            ->set('bannerFile', UploadedFile::fake()->image('banner.png', 600, 120))
            ->call('save')
            ->assertHasNoErrors();

        $brand = Brand::where('slug', 'atlas')->firstOrFail();
        Storage::disk('public')->assertExists([$brand->logo, $brand->card_banner]);
        \App\Models\Product::factory()->create(['brand_id' => $brand->id]); // API lists only brands with products

        $row = collect($this->getJson('/api/v1/brands')->assertOk()->json('data'))->firstWhere('id', $brand->id);
        $this->assertStringEndsWith($brand->card_banner, $row['card_banner']);

        // removing the banner keeps the logo
        Livewire::test(BrandManager::class)->call('edit', $brand->id)->call('removeImage', 'card_banner')->call('save');
        $this->assertNull($brand->fresh()->card_banner);
        $this->assertNotNull($brand->fresh()->logo);
    }

    public function test_public_settings_expose_storefront_images(): void
    {
        $s = PublicSettings::get('ar');
        foreach (['card_banner_1', 'card_banner_2', 'service_image_tire', 'why_us_image_1', 'installments_count'] as $key) {
            $this->assertArrayHasKey($key, $s);
        }
        $this->assertSame(4, (int) $s['installments_count']);
    }
}
