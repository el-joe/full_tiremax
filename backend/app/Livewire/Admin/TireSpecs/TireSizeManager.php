<?php

namespace App\Livewire\Admin\TireSpecs;

use App\Livewire\Concerns\WithCrudList;
use App\Models\TireSize;
use App\Models\TireSpecOption;
use App\Models\VehicleTireSize;
use Illuminate\Validation\Rule;
use Livewire\Attributes\Layout;
use Livewire\Attributes\On;
use Livewire\Attributes\Url;
use Livewire\Component;

/** Full tire sizes (width/aspect ratio R rim) that vehicles pick from; each part comes from the option lists. */
class TireSizeManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;
    use WithCrudList;

    #[Url(as: 'active', keep: false)]
    public string $activeFilter = '';

    protected array $filterKeys = ['activeFilter'];
    protected array $sortable = ['id', 'width', 'aspect_ratio', 'rim_diameter', 'created_at'];

    public bool $showForm = false;
    public array $form = ['width' => '', 'aspect_ratio' => '', 'rim_diameter' => '', 'is_active' => true];

    public function mount(): void
    {
        $this->authorizePermission('tire_specs.view');
        $this->sortBy = 'width';
        $this->sortDir = 'asc';
    }

    protected function rules(): array
    {
        $in = fn (string $type) => Rule::in(array_keys(TireSpecOption::choices($type)));

        return [
            'form.width' => ['required', $in('width')],
            'form.aspect_ratio' => ['required', $in('aspect_ratio')],
            'form.rim_diameter' => ['required', $in('rim_diameter')],
            'form.is_active' => ['boolean'],
        ];
    }

    public function openCreate(): void
    {
        $this->authorizePermission('tire_specs.create');
        $this->reset('form', 'editingId');
        $this->form['is_active'] = true;
        $this->showForm = true;
    }

    public function edit(int $id): void
    {
        $this->authorizePermission('tire_specs.update');
        $s = TireSize::findOrFail($id);
        $this->editingId = $id;
        $this->form = ['width' => (string) $s->width, 'aspect_ratio' => (string) $s->aspect_ratio, 'rim_diameter' => (string) $s->rim_diameter, 'is_active' => $s->is_active];
        $this->showForm = true;
    }

    public function save(): void
    {
        $this->authorizePermission($this->editingId ? 'tire_specs.update' : 'tire_specs.create');
        $this->validate();
        $key = ['width' => (int) $this->form['width'], 'aspect_ratio' => (int) $this->form['aspect_ratio'], 'rim_diameter' => (int) $this->form['rim_diameter']];
        $dup = TireSize::where($key)->when($this->editingId, fn ($q) => $q->where('id', '!=', $this->editingId))->exists();
        if ($dup) {
            $this->addError('form.width', __('messages.admin.tire_specs.size_exists'));
            return;
        }
        $size = $this->editingId ? TireSize::findOrFail($this->editingId) : new TireSize();
        $old = $size->exists ? $size->only(['width', 'aspect_ratio', 'rim_diameter']) : null;
        $size->fill($key + ['is_active' => (bool) $this->form['is_active']])->save();
        // vehicles store their sizes by value: keep them in step when a size is edited
        if ($old && $old !== $key) {
            VehicleTireSize::where($old)->update($key);
        }
        $this->showForm = false;
        $this->editingId = null;
        $this->toast(__('messages.success'));
    }

    public function toggleActive(int $id): void
    {
        $this->authorizePermission('tire_specs.update');
        $s = TireSize::findOrFail($id);
        $s->update(['is_active' => ! $s->is_active]);
    }

    public function confirmDelete(int $id): void
    {
        $this->authorizePermission('tire_specs.delete');
        $this->dispatch('confirm-delete', id: $id);
    }

    #[On('delete-confirmed')]
    public function delete(int $id): void
    {
        $this->authorizePermission('tire_specs.delete');
        $s = TireSize::findOrFail($id);
        VehicleTireSize::where($s->only(['width', 'aspect_ratio', 'rim_diameter']))->delete();
        $s->delete();
        $this->toast(__('messages.deleted'));
    }

    #[Layout('components.admin.layout')]
    public function render()
    {
        $this->authorizePermission('tire_specs.view');
        $sizes = TireSize::query()
            ->when($this->activeFilter !== '', fn ($q) => $q->where('is_active', $this->activeFilter === '1'))
            ->when($this->search !== '', function ($q) {
                $parts = preg_split('/\D+/', trim($this->search), -1, PREG_SPLIT_NO_EMPTY);
                foreach (array_slice($parts, 0, 3) as $i => $p) {
                    $q->where(['width', 'aspect_ratio', 'rim_diameter'][$i], 'like', "$p%");
                }
            })
            ->tap(fn ($q) => $this->applySort($q))
            ->paginate($this->pageSize());
        $vehicleCounts = VehicleTireSize::selectRaw('width, aspect_ratio, rim_diameter, count(*) c')->groupBy('width', 'aspect_ratio', 'rim_diameter')->get()
            ->mapWithKeys(fn ($r) => ["{$r->width}/{$r->aspect_ratio}/{$r->rim_diameter}" => $r->c]);
        $choices = ['width' => TireSpecOption::choices('width'), 'aspect_ratio' => TireSpecOption::choices('aspect_ratio'), 'rim_diameter' => TireSpecOption::choices('rim_diameter')];

        return view('livewire.admin.tire-specs.tire-size-manager', compact('sizes', 'vehicleCounts', 'choices'))
            ->title(__('messages.admin.tire_specs.titles.sizes'));
    }
}
