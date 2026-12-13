<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-xl font-bold">{{ __('messages.admin.flash_sales') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
                <x-admin.select wire:model.live="statusFilter" :options="[['value' => 'live', 'label' => __('messages.admin.live')], ['value' => 'upcoming', 'label' => __('messages.admin.upcoming')], ['value' => 'ended', 'label' => __('messages.admin.ended')]]" :searchable="false" placeholder="{{ __('messages.admin.status') }}" class="w-36" />
            </x-admin.filter-bar>
            @can('flash_sales.create')
<button wire:click="openCreate"
                class="bg-yellow-500 text-stone-950 font-bold px-4 py-2 rounded-lg text-sm">
                + {{ __('messages.admin.add_new') }}
            </button>
@endcan
        </div>
    </div>

    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60">
                <tr>
                    <th class="px-4 py-3 text-start">#</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.title') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.discount') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.window') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.status') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.products') }}</th>
                    <th class="px-4 py-3 text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($items as $sale)
                    @php
                        $status    = $sale->status;
                        $badgeClass = match($status) {
                            'active'   => 'bg-emerald-500/20 text-emerald-400',
                            'upcoming' => 'bg-sky-500/20 text-sky-400',
                            'expired'  => 'bg-stone-700 text-stone-400',
                            default    => 'bg-red-500/20 text-red-400',
                        };
                    @endphp
                    <tr class="hover:bg-stone-800/40">
                        <td class="px-4 py-3 text-stone-400">{{ $sale->id }}</td>
                        <td class="px-4 py-3 font-bold">{{ $sale->title }}</td>
                        <td class="px-4 py-3 text-yellow-400 font-semibold">{{ $sale->discount_percent }}%</td>
                        <td class="px-4 py-3 text-xs text-stone-400">
                            {{ $sale->starts_at->format('Y-m-d H:i') }}
                            → {{ $sale->ends_at->format('Y-m-d H:i') }}
                        </td>
                        <td class="px-4 py-3">
                            <span class="px-2 py-0.5 rounded-full text-xs {{ $badgeClass }}">{{ match($status) { 'active' => __('messages.admin.live'), 'upcoming' => __('messages.admin.upcoming'), 'expired' => __('messages.admin.expired'), default => __('messages.admin.inactive') } }}</span>
                        </td>
                        <td class="px-4 py-3 text-stone-400">{{ $sale->products_count }}</td>
                        <td class="px-4 py-3 text-end">
                            @can('flash_sales.update')
<button wire:click="edit({{ $sale->id }})"
                                class="text-yellow-500 text-xs me-3">{{ __('messages.admin.edit') }}</button>
@endcan
                            @can('flash_sales.delete')
<button wire:click="confirmDelete({{ $sale->id }})"
                                class="text-red-400 text-xs">{{ __('messages.admin.delete') }}</button>
@endcan
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="7" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td>
                    </tr>
                @endforelse
            </tbody>
        </table>
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    {{-- ── Create / Edit modal ─────────────────────────────────────────── --}}
    @if ($showForm)
        <div class="fixed inset-0 bg-black/60 flex items-center justify-center z-40 p-4"
            wire:click.self="$set('showForm', false)">
            <div class="bg-stone-900 border border-stone-800 rounded-2xl w-full max-w-2xl p-6 space-y-5 max-h-[90vh] overflow-y-auto">

                <div class="flex items-center justify-between">
                    <h3 class="text-lg font-bold">
                        {{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }} — {{ __('messages.admin.flash_sales') }}
                    </h3>
                    <button wire:click="$set('showForm', false)" class="text-stone-400 hover:text-stone-100">✕</button>
                </div>

                {{-- Basic info --}}
                <div class="grid sm:grid-cols-2 gap-3">
                    <div class="sm:col-span-2">
                        <label class="text-xs text-stone-400">{{ __('messages.admin.title') }}</label>
                        <input wire:model="form.title"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        @error('form.title') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.discount_percent') }}</label>
                        <input type="number" step="0.01" min="1" max="100" wire:model="form.discount_percent"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        @error('form.discount_percent') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div class="flex items-center gap-2 mt-5">
                        <label class="flex items-center gap-2">
                            <input type="checkbox" wire:model="form.is_active"
                                class="rounded bg-stone-800 border-stone-700 text-yellow-500">
                            <span class="text-sm">{{ __('messages.admin.active') }}</span>
                        </label>
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.starts_at') }}</label>
                        <input type="datetime-local" dir="ltr" wire:model="form.starts_at"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        @error('form.starts_at') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.ends_at') }}</label>
                        <input type="datetime-local" dir="ltr" wire:model="form.ends_at"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        @error('form.ends_at') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                </div>

                {{-- ── Product picker ──────────────────────────────────────── --}}
                <div class="border-t border-stone-800 pt-4 space-y-3">
                    <h4 class="text-sm font-semibold text-stone-200">{{ __('messages.admin.products_in_sale') }}
                        <span class="text-stone-500">({{ count($productIds) }})</span>
                    </h4>

                    {{-- Search --}}
                    <div class="relative" x-data="{ open: false }"
                        @focusin="open = true" @click.outside="open = false">
                        <input type="text" wire:model.live.debounce.300ms="productSearch"
                            placeholder="{{ __('messages.admin.search_by_name_sku') }}"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"
                            @focus="open = true">

                        @if ($searchResults->isNotEmpty())
                            <div x-show="open"
                                class="absolute z-50 top-full mt-1 left-0 right-0 bg-stone-800 border border-stone-700 rounded-lg shadow-2xl max-h-52 overflow-y-auto">
                                @foreach ($searchResults as $p)
                                    @if (! in_array($p->id, $productIds))
                                        @can('flash_sales.update')
<button type="button" wire:click="addProduct({{ $p->id }})"
                                            class="w-full flex items-center justify-between px-3 py-2 text-sm hover:bg-stone-700/60 text-left gap-2">
                                            <span>
                                                <span class="font-mono text-xs text-stone-400">{{ $p->sku }}</span>
                                                <span class="font-semibold"> {{ $p->name }}</span>
                                                @if ($p->brand) <span class="text-stone-400 text-xs">· {{ $p->brand->name }}</span> @endif
                                            </span>
                                            <span class="text-yellow-500 shrink-0">+ {{ __('messages.admin.add') }}</span>
                                        </button>
@endcan
                                    @endif
                                @endforeach
                            </div>
                        @elseif (mb_strlen(trim($productSearch)) >= 2 && $searchResults->isEmpty())
                            <div class="absolute z-50 top-full mt-1 left-0 right-0 bg-stone-800 border border-stone-700 rounded-lg px-3 py-3 text-sm text-stone-500">
                                {{ __('messages.admin.no_products_found') }}
                            </div>
                        @endif
                    </div>

                    {{-- Selected products list --}}
                    @if ($selectedProducts->isNotEmpty())
                        <div class="space-y-1 max-h-48 overflow-y-auto pr-1">
                            @foreach ($selectedProducts as $p)
                                <div class="flex items-center justify-between bg-stone-800/60 rounded-lg px-3 py-2 text-sm">
                                    <span>
                                        <span class="font-mono text-xs text-stone-400">{{ $p->sku }}</span>
                                        <span class="font-semibold"> {{ $p->name }}</span>
                                        @if ($p->brand) <span class="text-stone-400 text-xs">· {{ $p->brand->name }}</span> @endif
                                    </span>
                                    @can('flash_sales.update')
<button type="button" wire:click="removeProduct({{ $p->id }})"
                                        class="text-red-400 hover:text-red-300 text-xs shrink-0 ms-2">{{ __('messages.admin.remove') }}</button>
@endcan
                                </div>
                            @endforeach
                        </div>
                    @else
                        <p class="text-xs text-stone-500">{{ __('messages.admin.no_products_added') }}</p>
                    @endif
                </div>

                {{-- Actions --}}
                <div class="flex justify-end gap-2 pt-2 border-t border-stone-800">
                    <button wire:click="$set('showForm', false)"
                        class="px-4 py-2 rounded-lg bg-stone-800 text-sm">{{ __('messages.admin.cancel') }}</button>
                    @canany(['flash_sales.create', 'flash_sales.update'])
<button wire:click="save"
                        class="px-4 py-2 rounded-lg bg-yellow-500 text-stone-950 font-bold text-sm">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>
