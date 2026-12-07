<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <div>
            <h2 class="text-xl font-bold">{{ __('messages.admin.tire_specs.titles.' . $type) }}</h2>
            <p class="text-xs text-stone-500 mt-1">{{ __('messages.admin.tire_specs.hint') }}</p>
        </div>
        <div class="flex gap-2 flex-wrap items-center">
            <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$options->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>
            @can('tire_specs.create')
                <button wire:click="openCreate" class="bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold px-4 py-2 rounded-lg text-sm">
                    + {{ __('messages.admin.add_new') }}
                </button>
            @endcan
        </div>
    </div>

    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60 text-stone-300">
                <tr>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.tire_specs.value') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.tire_specs.label') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.sort_order') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.products') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.status') }}</th>
                    <th class="px-4 py-3 text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($options as $o)
                    <tr class="hover:bg-stone-800/40" wire:key="opt-{{ $o->id }}">
                        <td class="px-4 py-3 font-bold text-stone-100 text-base" dir="ltr">{{ $type === 'rim_diameter' ? 'R' . $o->value : $o->value }}</td>
                        <td class="px-4 py-3 text-stone-400" dir="ltr">{{ $o->label ?: '—' }}</td>
                        <td class="px-4 py-3 text-stone-400">{{ $o->sort_order }}</td>
                        <td class="px-4 py-3 text-stone-400">{{ $usage[$o->value] ?? 0 }}</td>
                        <td class="px-4 py-3">
                            <button type="button" wire:click="toggleActive({{ $o->id }})" @cannot('tire_specs.update') disabled @endcannot
                                class="px-2 py-0.5 rounded-full text-xs {{ $o->is_active ? 'bg-emerald-500/20 text-emerald-400' : 'bg-stone-700 text-stone-300' }}">
                                {{ $o->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </button>
                        </td>
                        <td class="px-4 py-3 text-end whitespace-nowrap">
                            @can('tire_specs.update')
                                <button wire:click="edit({{ $o->id }})" class="text-yellow-500 hover:underline text-xs me-3">{{ __('messages.admin.edit') }}</button>
                            @endcan
                            @can('tire_specs.delete')
                                <button wire:click="confirmDelete({{ $o->id }})" class="text-red-400 hover:underline text-xs">{{ __('messages.admin.delete') }}</button>
                            @endcan
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="6" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td></tr>
                @endforelse
            </tbody>
        </table>
        <div class="p-3">{{ $options->links() }}</div>
    </div>

    @if ($showForm)
        <div class="fixed inset-0 bg-black/60 flex items-center justify-center z-40 p-4" wire:click.self="$set('showForm', false)">
            <div class="bg-stone-900 border border-stone-800 rounded-2xl w-full max-w-lg p-6 space-y-4">
                <div class="flex justify-between items-center">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }} · {{ __('messages.admin.tire_specs.titles.' . $type) }}</h3>
                    <button wire:click="$set('showForm', false)" class="text-stone-400 hover:text-stone-100">✕</button>
                </div>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.tire_specs.value') }}</label>
                        <input wire:model="form.value" dir="ltr" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"
                            placeholder="{{ ['width' => '205', 'aspect_ratio' => '55', 'rim_diameter' => '16', 'load_index' => '91', 'speed_rating' => 'V'][$type] }}">
                        @error('form.value') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.tire_specs.label') }} ({{ __('messages.admin.optional') }})</label>
                        <input wire:model="form.label" dir="ltr" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"
                            placeholder="{{ $type === 'speed_rating' ? 'V — 240 km/h' : '' }}">
                        @error('form.label') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.sort_order') }}</label>
                        <input type="number" wire:model="form.sort_order" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                    </div>
                    <label class="flex items-center gap-2 mt-6">
                        <input type="checkbox" wire:model="form.is_active" class="rounded bg-stone-800 border-stone-700 text-yellow-500">
                        <span class="text-sm">{{ __('messages.admin.active') }}</span>
                    </label>
                </div>
                <div class="flex justify-end gap-2 pt-2 border-t border-stone-800">
                    <button wire:click="$set('showForm', false)" class="px-4 py-2 rounded-lg bg-stone-800 hover:bg-stone-700 text-sm">{{ __('messages.admin.cancel') }}</button>
                    <button wire:click="save" class="px-4 py-2 rounded-lg bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold text-sm">{{ __('messages.admin.save') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
