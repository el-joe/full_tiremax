<?php

namespace App\Livewire\Admin\Vehicles;

use App\Livewire\Concerns\WithCrudList;
use App\Models\Vehicle;
use App\Models\VehicleMake;
use App\Models\VehicleModel;
use Livewire\Attributes\Layout;
use Livewire\Attributes\On;
use Livewire\Attributes\Url;
use Livewire\Component;

class VehicleManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    use WithCrudList;

    #[Url(as: 'make', keep: false)]
    public ?int $makeId = null;
    #[Url(as: 'model', keep: false)]
    public ?int $modelId = null;
    #[Url(as: 'year', keep: false)]
    public string $yearFilter = '';
    #[Url(as: 'active', keep: false)]
    public string $activeFilter = '';

    protected array $filterKeys = ['makeId', 'modelId', 'yearFilter', 'activeFilter'];
    protected array $sortable = ['id', 'year_from', 'created_at'];


    public function updatedForm($value, string $key): void
    {
        if ($key === 'vehicle_make_id') {
            $this->form['vehicle_model_id'] = null; // a model from the previous make is never valid
        }
    }

    public function updatedMakeId(): void
    {
        $this->modelId = null;
    }


    public bool $showForm = false;
    public array $form = [
        'vehicle_make_id' => null,
        'vehicle_model_id' => null,
        'year_from' => null,
        'year_to' => null,
        'is_active' => true,
        'tire_size_ids' => [],
        'translations' => ['ar' => ['trim' => ''], 'en' => ['trim' => '']],
    ];

    protected function rules(): array
    {
        return [
            'form.vehicle_make_id' => ['required', 'integer', 'exists:vehicle_makes,id'],
            'form.vehicle_model_id' => ['required', 'integer', 'exists:vehicle_models,id'],
            'form.year_from' => ['nullable', 'integer', 'min:1980', 'max:2099'],
            'form.year_to' => ['nullable', 'integer', 'min:1980', 'max:2099'],
            'form.tire_size_ids' => ['array', 'max:60'],
            'form.tire_size_ids.*' => ['integer', 'exists:tire_sizes,id'],
        ];
    }

    public function openCreate(): void
    {
        $this->authorizePermission('vehicles.create');
        $this->reset('form', 'editingId');
        $this->form['translations'] = ['ar' => ['trim' => ''], 'en' => ['trim' => '']];
        $this->form['vehicle_make_id'] = $this->makeId;
        $this->form['vehicle_model_id'] = $this->modelId;
        $this->form['is_active'] = true;
        $this->showForm = true;
    }

    public function edit(int $id): void
    {
        $this->authorizePermission('vehicles.update');
        $v = Vehicle::with(['translations', 'tireSizes', 'model'])->findOrFail($id);
        $this->editingId = $id;
        $this->form = [
            'vehicle_make_id' => $v->model?->vehicle_make_id, // vehicles has no make column; derive it from the model
            'vehicle_model_id' => $v->vehicle_model_id,
            'year_from' => $v->year_from,
            'year_to' => $v->year_to,
            'is_active' => $v->is_active,
            // vehicle sizes are stored by value; map them back to the tire size records for the multi-select
            'tire_size_ids' => $v->tireSizes->map(fn ($t) => \App\Models\TireSize::firstOrCreate(['width' => $t->width, 'aspect_ratio' => $t->aspect_ratio, 'rim_diameter' => $t->rim_diameter])->id)->map(fn ($id) => (string) $id)->values()->all(),
            'translations' => [
                'ar' => ['trim' => optional($v->translate('ar'))->trim ?? ''],
                'en' => ['trim' => optional($v->translate('en'))->trim ?? ''],
            ],
        ];
        $this->showForm = true;
    }

    public function save(): void
    {
        $this->authorizePermission($this->editingId ? 'vehicles.update' : 'vehicles.create');
        $this->validate();
        $v = $this->editingId ? Vehicle::with('translations')->findOrFail($this->editingId) : new Vehicle();
        $v->fill([
            'vehicle_make_id' => (int) $this->form['vehicle_make_id'],
            'vehicle_model_id' => (int) $this->form['vehicle_model_id'],
            'year_from' => $this->form['year_from'] ?: null,
            'year_to' => $this->form['year_to'] ?: null,
            'is_active' => (bool) $this->form['is_active'],
        ])->save();
        foreach ($this->form['translations'] as $locale => $tr) {
            $v->translateOrNew($locale)->fill($tr);
        }
        $v->save();
        // tire sizes this vehicle takes (picked from admin → Tire sizes) – drives the by-vehicle product filter
        $v->tireSizes()->delete();
        $v->tireSizes()->createMany(\App\Models\TireSize::whereIn('id', $this->form['tire_size_ids'] ?? [])
            ->get(['width', 'aspect_ratio', 'rim_diameter'])->map->only(['width', 'aspect_ratio', 'rim_diameter'])->all());
        $this->showForm = false;
        $this->editingId = null;
        $this->dispatch('toast', icon: 'success', title: __('messages.success'));
    }

    public function confirmDelete(int $id): void
    {
        $this->authorizePermission('vehicles.delete');
        $this->dispatch('confirm-delete', id: $id);
    }
    #[On('delete-confirmed')]
    public function delete(int $id): void
    {
        $this->authorizePermission('vehicles.delete');
        Vehicle::findOrFail($id)->delete();
        $this->dispatch('toast', icon: 'success', title: __('messages.deleted'));
    }

    #[Layout('components.admin.layout', ['title' => 'Vehicles'])]
    public function render()
    {
        $this->authorizePermission('vehicles.view');
        $items = Vehicle::query()
            ->with(['translations','make.translations', 'model.translations'])
            ->when($this->makeId, fn ($q) => $q->whereHas('model', fn ($m) => $m->where('vehicle_make_id', $this->makeId)))
            ->when($this->modelId, fn ($q) => $q->where('vehicle_model_id', $this->modelId))
            ->when(is_numeric($this->yearFilter), fn ($q) => $q->where('year_from', '<=', (int) $this->yearFilter)
                ->where(fn ($w) => $w->whereNull('year_to')->orWhere('year_to', '>=', (int) $this->yearFilter)))
            ->when($this->activeFilter !== '', fn ($q) => $q->where('is_active', $this->activeFilter === '1'))
            ->when($this->search !== '', fn ($q) => $q->where(fn ($w) => $w
                ->whereHas('model', fn ($m) => $m->searchTranslated($this->search))
                ->orWhereHas('make', fn ($mk) => $mk->searchTranslated($this->search))
                ->orWhere('trim_code', 'like', "%{$this->search}%")
                ->orWhere('engine', 'like', "%{$this->search}%")
                ->orWhere('year_from', 'like', "%{$this->search}%")
                ->orWhere('year_to', 'like', "%{$this->search}%")))
            ->tap(fn ($q) => $this->applySort($q))
            ->paginate($this->pageSize());
        $makes = VehicleMake::with('translations')->orderBy('id')->get();
        $models = VehicleModel::with('translations')->when($this->makeId, fn($q, $mid) => $q->where('vehicle_make_id', $mid))->get();
        // the form lists only its own make's models (empty until a make is picked)
        $formMake = $this->form['vehicle_make_id'] ?? null;
        $formModels = $formMake ? VehicleModel::with('translations')->where('vehicle_make_id', $formMake)->get() : collect();
        $tireSizeOptions = \App\Models\TireSize::where('is_active', true)->orWhereIn('id', $this->form['tire_size_ids'] ?? [])
            ->orderBy('width')->orderBy('aspect_ratio')->orderBy('rim_diameter')->get()
            ->map(fn ($t) => ['value' => (string) $t->id, 'label' => $t->label])->all();

        return view('livewire.admin.vehicles.vehicle-manager', compact('items', 'makes', 'models', 'formModels', 'tireSizeOptions'));
    }
}
