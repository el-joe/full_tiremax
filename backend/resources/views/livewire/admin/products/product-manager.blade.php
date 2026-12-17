<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.products') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('products.import')
                <a href="{{ route('admin.products.import') }}" wire:navigate class="adm-btn adm-btn-ghost">⬆ {{ __('messages.admin.import.button') }}</a>
            @endcan
            @can('products.create')
<a href="{{ route('admin.products.create') }}"
                class="adm-btn adm-btn-primary">+
                {{ __('messages.admin.add_new') }}</a>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="type" :options="[['value' => 'tire', 'label' => __('messages.admin.tire')], ['value' => 'battery', 'label' => __('messages.admin.battery')]]" :searchable="false" placeholder="{{ __('messages.admin.all_types') }}" class="w-36" />
                <x-admin.select wire:model.live="brandFilter" :options="$brands->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_brands') }}" class="w-44" />
                <x-admin.select wire:model.live="categoryFilter" :options="$categories->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_categories') }}" class="w-44" />
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
                <x-admin.select wire:model.live="featuredFilter" :options="[['value' => '1', 'label' => __('messages.admin.yes')], ['value' => '0', 'label' => __('messages.admin.no')]]" :searchable="false" placeholder="{{ __('messages.admin.featured') }}" class="w-36" />
                <x-admin.select wire:model.live="stockFilter" :options="[['value' => 'in', 'label' => __('messages.admin.in_stock')], ['value' => 'low', 'label' => __('messages.admin.low_stock_le5')], ['value' => 'out', 'label' => __('messages.admin.out_of_stock')]]" :searchable="false" placeholder="{{ __('messages.admin.stock') }}" class="w-36" />
                <x-admin.select wire:model.live="onSale" :options="[['value' => '1', 'label' => __('messages.admin.yes')], ['value' => '0', 'label' => __('messages.admin.no')]]" :searchable="false" placeholder="{{ __('messages.admin.on_sale') }}" class="w-36" />
                <input type="number" wire:model.live.debounce.500ms="priceMin" placeholder="{{ __('messages.admin.min_price') }}" class="adm-input w-28"><input type="number" wire:model.live.debounce.500ms="priceMax" placeholder="{{ __('messages.admin.max_price') }}" class="adm-input w-28">
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.sku') }}</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.brand') }}</th>
                    <th>{{ __('messages.admin.type') }}</th>
                    <th>{{ __('messages.admin.price') }}</th>
                    <th>{{ __('messages.admin.stock') }}</th>
                    <th>{{ __('messages.admin.daftra') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $p)
                    <tr>
                        <td class="text-muted">{{ $p->id }}</td>
                        <td class="font-mono text-xs">{{ $p->sku }}</td>
                        <td class="font-bold">{{ $p->name }}
                            @if ($p->type === 'tire' && $p->tireSpec)
                                <div class="text-xs text-muted">{{ $p->tireSpec->size_string }}</div>
                            @endif
                        </td>
                        <td class="text-muted">{{ optional($p->brand)->name }}</td>
                        <td class="text-muted">{{ __('messages.admin.'.$p->type) }}</td>
                        <td>{{ number_format($p->effective_price) }} {{ __('messages.admin.currency') }}</td>
                        <td class="{{ $p->stock <= $p->low_stock_threshold ? 'text-warning' : '' }}">
                            {{ $p->stock }}
                        </td>
                        <td>
                            @if ($p->daftra_id)
                                <span class="adm-badge adm-badge-green font-mono">#{{ $p->daftra_id }}</span>
                            @else
                                <span class="text-muted text-xs">—</span>
                            @endif
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('products.update')
<button wire:click="toggleActive({{ $p->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">
                                {{ $p->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </button>
@endcan
                            @can('products.update')
<a href="{{ route('admin.products.edit', $p->id) }}" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></a>
@endcan
                            @can('products.delete')
<button wire:click="confirmDelete({{ $p->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="9"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
</div>