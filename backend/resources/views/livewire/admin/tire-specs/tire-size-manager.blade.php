<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <div>
            <h2 class="text-xl font-bold">{{ __('messages.admin.tire_specs.titles.sizes') }}</h2>
            <p class="text-xs text-stone-500 mt-1">{{ __('messages.admin.tire_specs.sizes_hint') }}</p>
        </div>
        <div class="flex gap-2 flex-wrap items-center">
            <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$sizes->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>
            @can('tire_specs.create')
                <button wire:click="openCreate" class="bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold px-4 py-2 rounded-lg text-sm">+ {{ __('messages.admin.add_new') }}</button>
            @endcan
        </div>
    </div>

    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60 text-stone-300">
                <tr>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.tire_specs.size') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.vehicles') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.status') }}</th>
                    <th class="px-4 py-3 text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($sizes as $s)
                    <tr class="hover:bg-stone-800/40" wire:key="size-{{ $s->id }}">
                        <td class="px-4 py-3 font-bold text-stone-100 text-base" dir="ltr">{{ $s->label }}</td>
                        <td class="px-4 py-3 text-stone-400">{{ $vehicleCounts["{$s->width}/{$s->aspect_ratio}/{$s->rim_diameter}"] ?? 0 }}</td>
                        <td class="px-4 py-3">
                            <button type="button" wire:click="toggleActive({{ $s->id }})" @cannot('tire_specs.update') disabled @endcannot
                                class="px-2 py-0.5 rounded-full text-xs {{ $s->is_active ? 'bg-emerald-500/20 text-emerald-400' : 'bg-stone-700 text-stone-300' }}">
                                {{ $s->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </button>
                        </td>
                        <td class="px-4 py-3 text-end whitespace-nowrap">
                            @can('tire_specs.update')<button wire:click="edit({{ $s->id }})" class="text-yellow-500 hover:underline text-xs me-3">{{ __('messages.admin.edit') }}</button>@endcan
                            @can('tire_specs.delete')<button wire:click="confirmDelete({{ $s->id }})" class="text-red-400 hover:underline text-xs">{{ __('messages.admin.delete') }}</button>@endcan
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td></tr>
                @endforelse
            </tbody>
        </table>
        <div class="p-3">{{ $sizes->links() }}</div>
    </div>

    @if ($showForm)
        <div class="fixed inset-0 bg-black/60 flex items-center justify-center z-40 p-4" wire:click.self="$set('showForm', false)">
            <div class="bg-stone-900 border border-stone-800 rounded-2xl w-full max-w-xl p-6 space-y-4">
                <div class="flex justify-between items-center">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }} · {{ __('messages.admin.tire_specs.titles.sizes') }}</h3>
                    <button wire:click="$set('showForm', false)" class="text-stone-400 hover:text-stone-100">✕</button>
                </div>
                <div class="grid sm:grid-cols-3 gap-3">
                    @foreach (['width' => 'width', 'aspect_ratio' => 'aspect_ratio', 'rim_diameter' => 'rim_diameter'] as $field => $type)
                        <div>
                            <label class="text-xs text-stone-400">{{ __('messages.admin.tire_specs.fields.' . $type) }}</label>
                            <x-admin.select wire:model="form.{{ $field }}" :searchable="true" :nullable="false"
                                :options="collect($choices[$field])->map(fn ($l, $v) => ['value' => (string) $v, 'label' => $field === 'rim_diameter' ? 'R' . $l : $l])->values()->all()" />
                            @error("form.$field") <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                        </div>
                    @endforeach
                </div>
                <label class="flex items-center gap-2">
                    <input type="checkbox" wire:model="form.is_active" class="rounded bg-stone-800 border-stone-700 text-yellow-500">
                    <span class="text-sm">{{ __('messages.admin.active') }}</span>
                </label>
                <div class="flex justify-end gap-2 pt-2 border-t border-stone-800">
                    <button wire:click="$set('showForm', false)" class="px-4 py-2 rounded-lg bg-stone-800 hover:bg-stone-700 text-sm">{{ __('messages.admin.cancel') }}</button>
                    <button wire:click="save" class="px-4 py-2 rounded-lg bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold text-sm">{{ __('messages.admin.save') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
