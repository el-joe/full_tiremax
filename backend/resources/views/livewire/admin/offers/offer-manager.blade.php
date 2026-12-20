<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.offers') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('offers.create')
<button
                wire:click="openCreate" class="adm-btn adm-btn-primary">+
                {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
                <x-admin.select wire:model.live="statusFilter" :options="[['value' => 'live', 'label' => __('messages.admin.live')], ['value' => 'upcoming', 'label' => __('messages.admin.upcoming')], ['value' => 'expired', 'label' => __('messages.admin.expired')]]" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-36" />
                <x-admin.select wire:model.live="typeFilter" :options="[['value' => 'percent', 'label' => __('messages.admin.percent')], ['value' => 'fixed', 'label' => __('messages.admin.fixed')]]" :searchable="false" placeholder="{{ __('messages.admin.all_types') }}" class="w-36" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.code') }}</th>
                    <th>{{ __('messages.admin.title') }}</th>
                    <th>{{ __('messages.admin.discount') }}</th>
                    <th>{{ __('messages.admin.min_subtotal') }}</th>
                    <th>{{ __('messages.admin.window') }}</th>
                    <th>{{ __('messages.admin.used') }}</th>
                    <th>{{ __('messages.admin.active') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $o)
                    <tr>
                        <td class="font-mono text-gold-ink">{{ $o->code }}</td>
                        <td class="font-bold">{{ $o->title }}
                            @foreach (['products', 'governorates', 'customers'] as $target)
                                @if ($o->{$target . '_count'}) <span class="adm-badge adm-badge-gray">{{ __('messages.admin.offer_targets.' . $target) }}: {{ $o->{$target . '_count'} }}</span> @endif
                            @endforeach
                        </td>
                        <td>
                            {{ $o->discount_type === 'percent' ? $o->discount_value . '%' : number_format($o->discount_value) . ' ' . __('messages.admin.currency') }}
                        </td>
                        <td>{{ $o->min_subtotal > 0 ? number_format($o->min_subtotal) . ' ' . __('messages.admin.currency') : '—' }}</td>
                        <td class="text-xs text-muted"><bdi dir="ltr">{{ optional($o->starts_at)->format('Y-m-d') ?? '∞' }}</bdi> →
                            <bdi dir="ltr">{{ optional($o->ends_at)->format('Y-m-d') ?? '∞' }}</bdi>
                        </td>
                        <td>{{ $o->used_count }}{{ $o->usage_limit ? '/' . $o->usage_limit : '' }}</td>
                        <td>
                            <span class="adm-badge {{ $o->is_active ? 'adm-badge-green' : 'adm-badge-red' }}">{{ $o->is_active ? __('messages.admin.yes') : __('messages.admin.no') }}</span>
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('offers.update')
<button wire:click="edit({{ $o->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('offers.delete')
<button wire:click="confirmDelete({{ $o->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div
                class="adm-modal max-w-2xl space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}
                </h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div><label class="adm-label" for="f-form.code">{{ __('messages.admin.code') }}</label><input dir="ltr" id="f-form.code" wire:model="form.code"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label">{{ __('messages.admin.discount_type') }}</label><x-admin.select
                            wire:model="form.discount_type" :options="[['value' => 'percent', 'label' => __('messages.admin.percent')], ['value' => 'fixed', 'label' => __('messages.admin.fixed')]]" :searchable="false" :nullable="false"
                            placeholder="{{ __('messages.admin.select_type') }}" /></div>
                    <div><label class="adm-label" for="f-form.discount_value">{{ __('messages.admin.discount_value') }}</label><input id="f-form.discount_value" type="number" step="0.01"
                            wire:model="form.discount_value"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.min_subtotal">{{ __('messages.admin.min_subtotal') }}</label><input id="f-form.min_subtotal" type="number"
                            wire:model="form.min_subtotal"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.ar.title">{{ __('messages.admin.title_ar') }}</label><input id="f-form.translations.ar.title"
                            wire:model="form.translations.ar.title"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.en.title">{{ __('messages.admin.title_en') }}</label><input id="f-form.translations.en.title"
                            wire:model="form.translations.en.title"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.starts_at">{{ __('messages.admin.starts_at') }}</label><input id="f-form.starts_at" type="datetime-local" dir="ltr"
                            wire:model="form.starts_at"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.ends_at">{{ __('messages.admin.ends_at') }}</label><input id="f-form.ends_at" type="datetime-local" dir="ltr"
                            wire:model="form.ends_at"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.usage_limit">{{ __('messages.admin.usage_limit') }}</label><input id="f-form.usage_limit" type="number"
                            wire:model="form.usage_limit"
                            class="adm-input w-full"></div>
                    <fieldset class="sm:col-span-2 border-t border-line pt-3 space-y-3">
                        <legend class="font-bold text-sm">{{ __('messages.admin.offer_targets.title') }}</legend>
                        <p class="text-xs text-muted">{{ __('messages.admin.offer_targets.hint') }}</p>
                        @foreach (['products', 'governorates', 'customers'] as $target)
                            <div><label class="adm-label">{{ __('messages.admin.offer_targets.' . $target) }}</label>
                                <x-admin.select wire:model="form.{{ $target }}" :options="$targets[$target]" :multiple="true" placeholder="{{ __('messages.admin.all') }}" /></div>
                        @endforeach
                    </fieldset>
                    <label class="sm:col-span-2 flex items-start gap-3 cursor-pointer"><input type="checkbox" role="switch" wire:model="form.notify_customers" class="adm-switch mt-1">
                        <span>{{ __('messages.admin.offer_targets.notify') }}<span class="block text-xs text-muted">{{ __('messages.admin.offer_targets.notify_hint') }}</span></span></label>
                    <label class="sm:col-span-2 flex items-start gap-3 cursor-pointer"><input type="checkbox" role="switch" wire:model="form.first_order_only" class="adm-switch mt-1">
                        <span>{{ __('messages.admin.offer_targets.first_order_only') }}<span class="block text-xs text-muted">{{ __('messages.admin.offer_targets.first_order_only_hint') }}</span></span></label>
                    <label class="flex items-center gap-2 mt-6"><input type="checkbox" wire:model="form.is_active"
                            class="adm-check"> {{ __('messages.admin.active') }}</label>
                </div>
                @if ($errors->any()) <ul class="text-danger text-xs space-y-1">@foreach ($errors->all() as $e) <li>{{ $e }}</li> @endforeach</ul> @endif
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['offers.create', 'offers.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>