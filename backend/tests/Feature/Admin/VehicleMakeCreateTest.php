<?php

namespace Tests\Feature\Admin;

use App\Livewire\Admin\Vehicles\VehicleMakeManager;
use App\Livewire\Admin\Vehicles\VehicleManager;
use App\Models\Vehicle;
use App\Models\VehicleMake;
use App\Models\VehicleModel;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

class VehicleMakeCreateTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    public function test_admin_can_add_makes_even_with_arabic_only_or_repeated_names(): void
    {
        $this->actingAsAdmin(['vehicles.view', 'vehicles.create']);
        foreach ([['هيونداي', 'Hyundai'], ['كيا', 'كيا'], ['شانجان', 'شانجان']] as [$ar, $en]) {
            Livewire::test(VehicleMakeManager::class)->call('openCreate')
                ->set('form.translations.ar.name', $ar)->set('form.translations.en.name', $en)
                ->call('save')->assertHasNoErrors();
        }
        $this->assertSame(3, VehicleMake::count());
    }

    public function test_vehicle_form_lists_only_the_picked_makes_models_and_saves(): void // chat 2026-12-13
    {
        $this->actingAsAdmin(['vehicles.view', 'vehicles.create']);
        $toyota = VehicleMake::create(['slug' => 'toyota', 'is_active' => true, 'ar' => ['name' => 'تويوتا'], 'en' => ['name' => 'Toyota']]);
        $hyundai = VehicleMake::create(['slug' => 'hyundai', 'is_active' => true, 'ar' => ['name' => 'هيونداي'], 'en' => ['name' => 'Hyundai']]);
        $camry = VehicleModel::create(['vehicle_make_id' => $toyota->id, 'slug' => 'camry', 'is_active' => true, 'ar' => ['name' => 'كامري'], 'en' => ['name' => 'Camry']]);
        $elantra = VehicleModel::create(['vehicle_make_id' => $hyundai->id, 'slug' => 'elantra', 'is_active' => true, 'ar' => ['name' => 'إلنترا'], 'en' => ['name' => 'Elantra']]);

        // list filtered by Toyota in the URL must not leak into the form
        $c = Livewire::withQueryParams(['make' => $toyota->id])->test(VehicleManager::class)->call('openCreate')
            ->set('form.vehicle_make_id', $toyota->id)->set('form.vehicle_model_id', $camry->id)
            ->set('form.vehicle_make_id', $hyundai->id);
        $this->assertNull($c->get('form.vehicle_model_id'));
        $this->assertSame([$elantra->id], $c->viewData('formModels')->pluck('id')->all());

        $c->set('form.vehicle_model_id', $elantra->id)->set('form.year_from', 2020)->set('form.year_to', 2024)
            ->call('save')->assertHasNoErrors();
        $this->assertSame($elantra->id, Vehicle::first()?->vehicle_model_id);
    }
}
