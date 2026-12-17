<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.vehicle_models') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('vehicles.create')
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="makeId" :options="$makes->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_makes') }}" class="w-44" />
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.make') }}</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $m)
                    <tr>
                        <td class="text-muted">{{ $m->id }}</td>
                        <td>{{ optional($m->make)->name }}</td>
                        <td class="font-bold">{{ $m->name }}</td>
                        <td class="text-end"><div class="adm-actions">
                            @can('vehicles.update')
<button wire:click="edit({{ $m->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('vehicles.delete')
<button wire:click="confirmDelete({{ $m->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="4"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-xl space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}
                </h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div class="sm:col-span-2"><label class="adm-label">{{ __('messages.admin.make') }}</label>
                        <x-admin.select wire:model="form.vehicle_make_id" :options="$makes->map(fn($mk) => ['value' => $mk->id, 'label' => $mk->name])->all()" placeholder="—" />
                        @error('form.vehicle_make_id') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div><label class="adm-label" for="f-form.translations.ar.name">{{ __('messages.admin.name_ar') }}</label><input id="f-form.translations.ar.name"
                            wire:model="form.translations.ar.name"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.en.name">{{ __('messages.admin.name_en') }}</label><input id="f-form.translations.en.name"
                            wire:model="form.translations.en.name"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.slug">{{ __('messages.admin.slug') }}</label><input dir="ltr" id="f-form.slug" wire:model="form.slug"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.sort_order">{{ __('messages.admin.sort_order') }}</label><input id="f-form.sort_order" type="number"
                            wire:model="form.sort_order"
                            class="adm-input w-full"></div>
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