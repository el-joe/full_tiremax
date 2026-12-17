<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.governorates') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('governorates.create')
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
                <x-admin.select wire:model.live="basraFilter" :options="[['value' => '1', 'label' => __('messages.admin.yes')], ['value' => '0', 'label' => __('messages.admin.no')]]" :searchable="false" placeholder="{{ __('messages.admin.basra') }}?" class="w-36" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.code') }}</th>
                    <th>{{ __('messages.admin.shipping') }}</th>
                    <th>{{ __('messages.admin.basra') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $g)
                    <tr>
                        <td class="text-muted">{{ $g->id }}</td>
                        <td class="font-bold">{{ $g->name }}</td>
                        <td class="text-muted">{{ $g->code }}</td>
                        <td>{{ number_format($g->shipping_fee) }} {{ __('messages.admin.currency') }}</td>
                        <td>
                            {!! $g->is_basra ? '<span class="text-success">✓</span>' : '<span class="text-muted">—</span>' !!}
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('governorates.update')
<button wire:click="edit({{ $g->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('governorates.delete')
<button wire:click="confirmDelete({{ $g->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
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
                    <div><label class="adm-label" for="f-form.translations.ar.name">{{ __('messages.admin.name_ar') }}</label><input id="f-form.translations.ar.name"
                            wire:model="form.translations.ar.name"
                            class="adm-input w-full">@error('form.translations.ar.name')
                            <p class="adm-error">{{ $message }}</p>@enderror</div>
                    <div><label class="adm-label" for="f-form.translations.en.name">{{ __('messages.admin.name_en') }}</label><input id="f-form.translations.en.name"
                            wire:model="form.translations.en.name"
                            class="adm-input w-full">@error('form.translations.en.name')
                            <p class="adm-error">{{ $message }}</p>@enderror</div>
                    <div><label class="adm-label" for="f-form.code">{{ __('messages.admin.code') }}</label><input dir="ltr" id="f-form.code" wire:model="form.code"
                            class="adm-input w-full">@error('form.code')
                            <p class="adm-error">{{ $message }}</p>@enderror</div>
                    <div><label class="adm-label" for="f-form.shipping_fee">{{ __('messages.admin.shipping_fee') }} ({{ __('messages.admin.currency') }})</label><input id="f-form.shipping_fee" type="number"
                            wire:model="form.shipping_fee"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.sort_order">{{ __('messages.admin.sort_order') }}</label><input id="f-form.sort_order" type="number"
                            wire:model="form.sort_order"
                            class="adm-input w-full"></div>
                    <div class="flex flex-col gap-2 mt-6">
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_basra"
                                class="adm-check"> {{ __('messages.admin.is_basra') }}</label>
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_active"
                                class="adm-check">
                            {{ __('messages.admin.active') }}</label>
                    </div>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['governorates.create', 'governorates.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>