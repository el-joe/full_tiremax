<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.flash_sales') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('flash_sales.create')
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}
            </button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
                <x-admin.select wire:model.live="statusFilter" :options="[['value' => 'live', 'label' => __('messages.admin.live')], ['value' => 'upcoming', 'label' => __('messages.admin.upcoming')], ['value' => 'ended', 'label' => __('messages.admin.ended')]]" :searchable="false" placeholder="{{ __('messages.admin.status') }}" class="w-36" />
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.title') }}</th>
                    <th>{{ __('messages.admin.discount') }}</th>
                    <th>{{ __('messages.admin.window') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.products') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $sale)
                    @php
                        $status    = $sale->status;
                        $badgeClass = match($status) {
                            'active'   => 'adm-badge-green',
                            'upcoming' => 'adm-badge-blue',
                            'expired'  => 'adm-badge-gray',
                            default    => 'adm-badge-red',
                        };
                    @endphp
                    <tr>
                        <td class="text-muted">{{ $sale->id }}</td>
                        <td class="font-bold">{{ $sale->title }}</td>
                        <td class="text-gold-ink font-semibold">{{ $sale->discount_percent }}%</td>
                        <td class="text-xs text-muted">
                            <bdi dir="ltr">{{ $sale->starts_at->format('Y-m-d H:i') }}</bdi>
                            → <bdi dir="ltr">{{ $sale->ends_at->format('Y-m-d H:i') }}</bdi>
                        </td>
                        <td>
                            <span class="adm-badge {{ $badgeClass }}">{{ match($status) { 'active' => __('messages.admin.live'), 'upcoming' => __('messages.admin.upcoming'), 'expired' => __('messages.admin.expired'), default => __('messages.admin.inactive') } }}</span>
                        </td>
                        <td class="text-muted">{{ $sale->products_count }}</td>
                        <td class="text-end"><div class="adm-actions">
                            @can('flash_sales.update')
<button wire:click="edit({{ $sale->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('flash_sales.delete')
<button wire:click="confirmDelete({{ $sale->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="7"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    {{-- ── Create / Edit modal ─────────────────────────────────────────── --}}
    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-2xl space-y-5">

                <div class="flex items-center justify-between">
                    <h3 class="text-lg font-bold">
                        {{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }} — {{ __('messages.admin.flash_sales') }}
                    </h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>

                {{-- Basic info --}}
                <div class="grid sm:grid-cols-2 gap-3">
                    <div class="sm:col-span-2">
                        <label class="adm-label" for="f-form.title">{{ __('messages.admin.title') }}</label>
                        <input id="f-form.title" wire:model="form.title"
                            class="adm-input w-full">
                        @error('form.title') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.discount_percent">{{ __('messages.admin.discount_percent') }}</label>
                        <input id="f-form.discount_percent" type="number" step="0.01" min="1" max="100" wire:model="form.discount_percent"
                            class="adm-input w-full">
                        @error('form.discount_percent') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div class="flex items-center gap-2 mt-5">
                        <label class="flex items-center gap-2">
                            <input type="checkbox" wire:model="form.is_active"
                                class="adm-check">
                            <span class="text-sm">{{ __('messages.admin.active') }}</span>
                        </label>
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.starts_at">{{ __('messages.admin.starts_at') }}</label>
                        <input id="f-form.starts_at" type="datetime-local" dir="ltr" wire:model="form.starts_at"
                            class="adm-input w-full">
                        @error('form.starts_at') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.ends_at">{{ __('messages.admin.ends_at') }}</label>
                        <input id="f-form.ends_at" type="datetime-local" dir="ltr" wire:model="form.ends_at"
                            class="adm-input w-full">
                        @error('form.ends_at') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                </div>

                {{-- ── Product picker ──────────────────────────────────────── --}}
                <div class="border-t border-line pt-4 space-y-3">
                    <h4 class="text-sm font-semibold text-ink">{{ __('messages.admin.products_in_sale') }}
                        <span class="text-muted">({{ count($productIds) }})</span>
                    </h4>

                    {{-- Search --}}
                    <div class="relative" x-data="{ open: false }"
                        @focusin="open = true" @click.outside="open = false">
                        <input type="text" wire:model.live.debounce.300ms="productSearch"
                            placeholder="{{ __('messages.admin.search_by_name_sku') }}"
                            class="adm-input w-full"
                            @focus="open = true">

                        @if ($searchResults->isNotEmpty())
                            <div x-show="open"
                                class="absolute z-50 top-full mt-1 left-0 right-0 bg-subtle border border-line rounded-lg shadow-2xl max-h-52 overflow-y-auto">
                                @foreach ($searchResults as $p)
                                    @if (! in_array($p->id, $productIds))
                                        @can('flash_sales.update')
<button type="button" wire:click="addProduct({{ $p->id }})"
                                            class="w-full flex items-center justify-between px-3 py-2 text-sm hover:bg-subtle text-left gap-2">
                                            <span>
                                                <span class="font-mono text-xs text-muted">{{ $p->sku }}</span>
                                                <span class="font-semibold"> {{ $p->name }}</span>
                                                @if ($p->brand) <span class="text-muted text-xs">· {{ $p->brand->name }}</span> @endif
                                            </span>
                                            <span class="text-gold-ink shrink-0">+ {{ __('messages.admin.add') }}</span>
                                        </button>
@endcan
                                    @endif
                                @endforeach
                            </div>
                        @elseif (mb_strlen(trim($productSearch)) >= 2 && $searchResults->isEmpty())
                            <div class="absolute z-50 top-full mt-1 left-0 right-0 bg-subtle border border-line rounded-lg px-3 py-3 text-sm text-muted">
                                {{ __('messages.admin.no_products_found') }}
                            </div>
                        @endif
                    </div>

                    {{-- Selected products list --}}
                    @if ($selectedProducts->isNotEmpty())
                        <div class="space-y-1 max-h-48 overflow-y-auto pr-1">
                            @foreach ($selectedProducts as $p)
                                <div class="flex items-center justify-between bg-subtle rounded-lg px-3 py-2 text-sm">
                                    <span>
                                        <span class="font-mono text-xs text-muted">{{ $p->sku }}</span>
                                        <span class="font-semibold"> {{ $p->name }}</span>
                                        @if ($p->brand) <span class="text-muted text-xs">· {{ $p->brand->name }}</span> @endif
                                    </span>
                                    @can('flash_sales.update')
<button type="button" wire:click="removeProduct({{ $p->id }})"
                                        class="text-danger text-xs shrink-0 ms-2">{{ __('messages.admin.remove') }}</button>
@endcan
                                </div>
                            @endforeach
                        </div>
                    @else
                        <p class="text-xs text-muted">{{ __('messages.admin.no_products_added') }}</p>
                    @endif
                </div>

                {{-- Actions --}}
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['flash_sales.create', 'flash_sales.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>
