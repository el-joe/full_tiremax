<?php

namespace Tests\Feature\Admin;

use App\Livewire\Admin\Products\ProductForm;
use App\Livewire\Admin\TireSpecs\TireSizeManager;
use App\Livewire\Admin\TireSpecs\TireSpecOptionManager;
use App\Livewire\Admin\Vehicles\VehicleManager;
use App\Models\Brand;
use App\Models\Product;
use App\Models\TireSize;
use App\Models\TireSpecOption;
use App\Models\Vehicle;
use App\Models\VehicleMake;
use App\Models\VehicleModel;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class TireSpecModulesTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    private function perms(): array
    {
        return ['tire_specs.view', 'tire_specs.create', 'tire_specs.update', 'tire_specs.delete'];
    }

    public function test_option_pages_are_gated_and_validate_values(): void
    {
        $this->actingAsAdmin(['tire_specs.view']);
        Livewire::test(TireSpecOptionManager::class, ['type' => 'width'])->call('openCreate')->assertForbidden();
        $this->get(route('admin.tire-specs.index', 'width'))->assertOk();
        $this->get('/admin/tire-specs/nonsense')->assertNotFound();

        $this->actingAsAdmin($this->perms());
        $c = Livewire::test(TireSpecOptionManager::class, ['type' => 'width'])->call('openCreate');
        $c->set('form.value', 'abc')->call('save')->assertHasErrors('form.value');
        $c->set('form.value', '205')->call('save')->assertHasErrors('form.value'); // already seeded → unique per type
        $c->set('form.value', '999')->call('save')->assertHasNoErrors();
        $this->assertTrue(TireSpecOption::ofType('width')->where('value', '999')->exists());

        $s = Livewire::test(TireSpecOptionManager::class, ['type' => 'speed_rating'])->call('openCreate');
        $s->set('form.value', 'ab')->call('save')->assertHasNoErrors();
        $this->assertTrue(TireSpecOption::ofType('speed_rating')->where('value', 'AB')->exists());
    }

    public function test_value_used_by_a_product_cannot_be_deleted(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(array_merge($this->perms(), ['products.view', 'products.create', 'products.update']));
        $brand = Brand::first() ?? Brand::create(['slug' => 'b', 'is_active' => true]);

        Livewire::test(ProductForm::class)
            ->set('form.type', 'tire')->set('form.sku', 'T-1')->set('form.brand_id', $brand->id)->set('form.price', 100000)->set('form.stock', 5)
            ->set('form.translations.ar.name', 'إطار')->set('form.translations.en.name', 'Tire')
            ->set('form.tire.width', '205')->set('form.tire.aspect_ratio', '55')->set('form.tire.rim_diameter', '16')
            ->call('save')->assertHasNoErrors();

        $opt = TireSpecOption::ofType('width')->where('value', '205')->first();
        Livewire::test(TireSpecOptionManager::class, ['type' => 'width'])->call('delete', $opt->id);
        $this->assertTrue($opt->fresh() !== null);
    }

    public function test_product_form_only_accepts_listed_values_and_stores_images_visible_in_api(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['products.view', 'products.create', 'products.update']);
        $brand = Brand::first() ?? Brand::create(['slug' => 'b', 'is_active' => true]);
        $base = fn () => Livewire::test(ProductForm::class)
            ->set('form.type', 'tire')->set('form.sku', 'T-2')->set('form.brand_id', $brand->id)->set('form.price', 100000)->set('form.stock', 5)
            ->set('form.translations.ar.name', 'إطار')->set('form.translations.en.name', 'Tire')
            ->set('form.tire.aspect_ratio', '55')->set('form.tire.rim_diameter', '16');

        $base()->set('form.tire.width', '1')->call('save')->assertHasErrors('form.tire.width');
        TireSpecOption::ofType('width')->where('value', '205')->update(['is_active' => false]); // deactivated values can't be chosen for new products
        $base()->set('form.tire.width', '205')->call('save')->assertHasErrors('form.tire.width');
        TireSpecOption::ofType('width')->where('value', '205')->update(['is_active' => true]);

        $base()->set('form.tire.width', '205')->set('newImages', [UploadedFile::fake()->image('tire.jpg', 600, 600)])->call('save')->assertHasNoErrors();

        $p = Product::where('sku', 'T-2')->firstOrFail();
        $this->assertSame(1, $p->images()->count());
        $row = collect($this->getJson('/api/v1/products?per_page=100')->assertOk()->json('data'))->firstWhere('id', $p->id);
        $this->assertNotNull($row);
        $this->assertNotEmpty($row['primary_image'] ?? null);
        $this->assertStringContainsString('/storage/products/', $row['primary_image']);
    }

    public function test_vehicle_tire_sizes_are_picked_from_the_list_and_drive_the_vehicle_filter(): void
    {
        $this->actingAsAdmin(['vehicles.view', 'vehicles.update', 'tire_specs.view', 'tire_specs.update']);
        $make = VehicleMake::create(['slug' => 'toyota', 'is_active' => true, 'ar' => ['name' => 'تويوتا'], 'en' => ['name' => 'Toyota']]);
        $model = VehicleModel::create(['vehicle_make_id' => $make->id, 'slug' => 'camry', 'is_active' => true, 'ar' => ['name' => 'كامري'], 'en' => ['name' => 'Camry']]);
        $vehicle = Vehicle::create(['vehicle_model_id' => $model->id, 'year_from' => 2018, 'year_to' => 2022, 'is_active' => true]);
        $a = TireSize::firstOrCreate(['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 16]);
        $b = TireSize::firstOrCreate(['width' => 225, 'aspect_ratio' => 45, 'rim_diameter' => 17]);

        Livewire::test(VehicleManager::class)->call('edit', $vehicle->id)
            ->set('form.tire_size_ids', [(string) $a->id, (string) $b->id])->call('save')->assertHasNoErrors();
        $this->assertEqualsCanonicalizing(['205/55/16', '225/45/17'], $vehicle->tireSizes()->get()->map(fn ($t) => "{$t->width}/{$t->aspect_ratio}/{$t->rim_diameter}")->all());

        Livewire::test(VehicleManager::class)->call('edit', $vehicle->id)->set('form.tire_size_ids', ['99999'])->call('save')->assertHasErrors('form.tire_size_ids.0');

        // editing a size updates vehicles that use it
        Livewire::test(TireSizeManager::class)->call('edit', $a->id)->set('form.rim_diameter', '17')->call('save')->assertHasNoErrors();
        $this->assertTrue($vehicle->tireSizes()->where(['width' => 205, 'aspect_ratio' => 55, 'rim_diameter' => 17])->exists());
    }

    public function test_public_options_endpoint_lists_only_active_values(): void
    {
        TireSpecOption::ofType('rim_diameter')->where('value', '16')->update(['is_active' => false]);
        $rims = collect($this->getJson('/api/v1/tire-specs/options')->assertOk()->json('data.rim_diameter'))->pluck('value');
        $this->assertFalse($rims->contains('16'));
        $this->assertTrue($rims->contains('17'));
    }
}
