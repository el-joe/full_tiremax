<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.vehicles') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('vehicles.create')
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="makeId" :options="$makes->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_makes') }}" class="w-44" />
                <x-admin.select wire:model.live="modelId" :options="$models->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_models') }}" class="w-44" />
                <input type="number" wire:model.live.debounce.500ms="yearFilter" placeholder="{{ __('messages.admin.year_placeholder') }}" class="adm-input w-24">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.make') }}</th>
                    <th>{{ __('messages.admin.model') }}</th>
                    <th>{{ __('messages.admin.years') }}</th>
                    <th>{{ __('messages.admin.trim') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $v)
                    <tr>
                        <td class="text-muted">{{ $v->id }}</td>
                        <td>{{ optional($v->make)->name }}</td>
                        <td class="font-bold">{{ optional($v->model)->name }}</td>
                        <td class="text-muted">{{ $v->year_from }}{{ $v->year_to ? ' – ' . $v->year_to : '' }}
                        </td>
                        <td class="text-muted">{{ optional($v->translate(app()->getLocale()))->trim }}</td>
                        <td class="text-end"><div class="adm-actions">
                            @can('vehicles.update')
<button wire:click="edit({{ $v->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('vehicles.delete')
<button wire:click="confirmDelete({{ $v->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-2xl space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}
                </h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div><label class="adm-label">{{ __('messages.admin.make') }}</label>
                        <x-admin.select wire:model.live="form.vehicle_make_id" :options="$makes->map(fn($mk) => ['value' => $mk->id, 'label' => $mk->name])->all()" placeholder="—" />
                        @error('form.vehicle_make_id') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div><label class="adm-label">{{ __('messages.admin.model') }}</label>
                        <x-admin.select wire:model="form.vehicle_model_id" :options="$formModels->map(fn($md) => ['value' => $md->id, 'label' => $md->name])->all()" placeholder="{{ empty($form['vehicle_make_id']) ? __('messages.admin.pick_make_first') : '—' }}" />
                        @error('form.vehicle_model_id') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div><label class="adm-label" for="f-form.year_from">{{ __('messages.admin.year_from') }}</label><input id="f-form.year_from" type="number"
                            wire:model="form.year_from"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.year_to">{{ __('messages.admin.year_to') }}</label><input id="f-form.year_to" type="number" wire:model="form.year_to"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.ar.trim">{{ __('messages.admin.trim_ar') }}</label><input id="f-form.translations.ar.trim"
                            wire:model="form.translations.ar.trim"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.en.trim">{{ __('messages.admin.trim_en') }}</label><input id="f-form.translations.en.trim"
                            wire:model="form.translations.en.trim"
                            class="adm-input w-full"></div>
                    <div class="sm:col-span-2">
                        <label class="adm-label">{{ __('messages.admin.tire_sizes') }}
                            <a href="{{ route('admin.tire-sizes.index') }}" class="text-gold-ink hover:underline ms-2" wire:navigate>{{ __('messages.admin.tire_specs.manage') }}</a></label>
                        <x-admin.select wire:model="form.tire_size_ids" :multiple="true" :options="$tireSizeOptions" :searchable="true"
                            placeholder="{{ __('messages.admin.tire_specs.select') }}" />
                        <p class="text-xs text-muted mt-1">{{ __('messages.admin.tire_sizes_hint') }}</p>
                        @error('form.tire_size_ids') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <label class="flex items-center gap-2 mt-6"><input type="checkbox" wire:model="form.is_active"
                            class="adm-check"> {{ __('messages.admin.active') }}</label>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['vehicles.create', 'vehicles.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>