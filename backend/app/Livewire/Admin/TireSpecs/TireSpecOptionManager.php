<?php

namespace App\Livewire\Admin\TireSpecs;

use App\Livewire\Concerns\WithCrudList;
use App\Models\TireSpec;
use App\Models\TireSpecOption;
use Illuminate\Validation\Rule;
use Livewire\Attributes\Layout;
use Livewire\Attributes\Locked;
use Livewire\Attributes\On;
use Livewire\Attributes\Url;
use Livewire\Component;

/** One admin page per tire spec type (widths, aspect ratios, rims, load indexes, speed ratings). */
class TireSpecOptionManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;
    use WithCrudList;

    #[Locked]
    public string $type = 'width';

    #[Url(as: 'active', keep: false)]
    public string $activeFilter = '';

    protected array $filterKeys = ['activeFilter'];
    protected array $sortable = ['id', 'sort_order', 'value', 'created_at'];

    public bool $showForm = false;
    public array $form = ['value' => '', 'label' => '', 'is_active' => true, 'sort_order' => 0];

    public function mount(string $type): void
    {
        abort_unless(in_array($type, TireSpecOption::TYPES, true), 404);
        $this->authorizePermission('tire_specs.view');
        $this->type = $type;
        $this->sortBy = 'sort_order';
        $this->sortDir = 'asc';
    }

    protected function rules(): array
    {
        $numeric = ! in_array($this->type, ['speed_rating'], true);

        return [
            'form.value' => ['required', 'string', 'max:10',
                ...($numeric ? ['regex:/^\d{1,3}$/'] : ['regex:/^[A-Za-z]{1,2}$/']),
                Rule::unique('tire_spec_options', 'value')->where('type', $this->type)->ignore($this->editingId)],
            'form.label' => ['nullable', 'string', 'max:60'],
            'form.is_active' => ['boolean'],
            'form.sort_order' => ['integer', 'min:0', 'max:65535'],
        ];
    }

    public function openCreate(): void
    {
        $this->authorizePermission('tire_specs.create');
        $this->reset('form', 'editingId');
        $this->form['sort_order'] = (int) TireSpecOption::ofType($this->type)->max('sort_order') + 1;
        $this->showForm = true;
    }

    public function edit(int $id): void
    {
        $this->authorizePermission('tire_specs.update');
        $o = TireSpecOption::ofType($this->type)->findOrFail($id);
        $this->editingId = $id;
        $this->form = ['value' => $o->value, 'label' => (string) $o->label, 'is_active' => $o->is_active, 'sort_order' => $o->sort_order];
        $this->showForm = true;
    }

    public function save(): void
    {
        $this->authorizePermission($this->editingId ? 'tire_specs.update' : 'tire_specs.create');
        if ($this->type === 'speed_rating') {
            $this->form['value'] = strtoupper(trim((string) $this->form['value']));
        }
        $this->validate();

        $o = $this->editingId ? TireSpecOption::ofType($this->type)->findOrFail($this->editingId) : new TireSpecOption(['type' => $this->type]);
        $o->fill([
            'value' => trim((string) $this->form['value']),
            'label' => $this->form['label'] ?: null,
            'is_active' => (bool) $this->form['is_active'],
            'sort_order' => (int) $this->form['sort_order'],
        ])->save();

        $this->showForm = false;
        $this->editingId = null;
        $this->toast(__('messages.success'));
    }

    public function toggleActive(int $id): void
    {
        $this->authorizePermission('tire_specs.update');
        $o = TireSpecOption::ofType($this->type)->findOrFail($id);
        $o->update(['is_active' => ! $o->is_active]);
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
        $o = TireSpecOption::ofType($this->type)->findOrFail($id);
        // a value still used by products can only be deactivated, so existing products keep a valid spec
        if ($this->usage([$o->value])[$o->value] ?? 0) {
            $this->dispatch('toast', icon: 'error', title: __('messages.admin.tire_specs.in_use'));
            return;
        }
        $o->delete();
        $this->toast(__('messages.deleted'));
    }

    /** value => number of products using it */
    private function usage(array $values): array
    {
        if ($this->type === 'load_index') {
            // legacy rows may store "91H": count by the numeric part
            return TireSpec::whereNotNull('load_index')->pluck('load_index')
                ->map(fn ($v) => preg_replace('/\D/', '', $v))->countBy()->only($values)->all();
        }

        return TireSpec::whereIn($this->type, $values)->groupBy($this->type)
            ->selectRaw("{$this->type} as v, count(*) as c")->pluck('c', 'v')->mapWithKeys(fn ($c, $v) => [(string) $v => $c])->all();
    }

    #[Layout('components.admin.layout')]
    public function render()
    {
        $this->authorizePermission('tire_specs.view');
        $options = TireSpecOption::ofType($this->type)
            ->when($this->activeFilter !== '', fn ($q) => $q->where('is_active', $this->activeFilter === '1'))
            ->when($this->search !== '', fn ($q) => $q->where(fn ($w) => $w->where('value', 'like', "%{$this->search}%")->orWhere('label', 'like', "%{$this->search}%")))
            ->tap(fn ($q) => $this->applySort($q))
            ->paginate($this->pageSize());
        $usage = $this->usage($options->pluck('value')->all());

        return view('livewire.admin.tire-specs.tire-spec-option-manager', compact('options', 'usage'))
            ->title(__('messages.admin.tire_specs.titles.' . $this->type));
    }
}
