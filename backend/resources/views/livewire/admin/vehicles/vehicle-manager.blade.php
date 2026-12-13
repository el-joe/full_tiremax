<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-xl font-bold">{{ __('messages.admin.vehicles') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="makeId" :options="$makes->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_makes') }}" class="w-44" />
                <x-admin.select wire:model.live="modelId" :options="$models->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_models') }}" class="w-44" />
                <input type="number" wire:model.live.debounce.500ms="yearFilter" placeholder="{{ __('messages.admin.year_placeholder') }}" class="w-24 bg-stone-800 border border-stone-700 rounded-lg px-2 py-2 text-sm">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>
            @can('vehicles.create')
<button wire:click="openCreate"
                class="bg-yellow-500 text-stone-950 font-bold px-4 py-2 rounded-lg text-sm">+
                {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60">
                <tr>
                    <th class="px-4 py-3 text-start">#</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.make') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.model') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.years') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.trim') }}</th>
                    <th class="px-4 py-3 text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($items as $v)
                    <tr class="hover:bg-stone-800/40">
                        <td class="px-4 py-3 text-stone-400">{{ $v->id }}</td>
                        <td class="px-4 py-3">{{ optional($v->make)->name }}</td>
                        <td class="px-4 py-3 font-bold">{{ optional($v->model)->name }}</td>
                        <td class="px-4 py-3 text-stone-400">{{ $v->year_from }}{{ $v->year_to ? ' – ' . $v->year_to : '' }}
                        </td>
                        <td class="px-4 py-3 text-stone-400">{{ optional($v->translate(app()->getLocale()))->trim }}</td>
                        <td class="px-4 py-3 text-end">
                            @can('vehicles.update')
<button wire:click="edit({{ $v->id }})"
                                class="text-yellow-500 text-xs me-3">{{ __('messages.admin.edit') }}</button>
@endcan
                            @can('vehicles.delete')
<button wire:click="confirmDelete({{ $v->id }})"
                                class="text-red-400 text-xs">{{ __('messages.admin.delete') }}</button>
@endcan
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td>
                    </tr>
                @endforelse
            </tbody>
        </table>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
    @if ($showForm)
        <div class="fixed inset-0 bg-black/60 flex items-center justify-center z-40 p-4"
            wire:click.self="$set('showForm', false)">
            <div class="bg-stone-900 border border-stone-800 rounded-2xl w-full max-w-2xl p-6 space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}
                </h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div><label class="text-xs text-stone-400">{{ __('messages.admin.make') }}</label>
                        <x-admin.select wire:model.live="form.vehicle_make_id" :options="$makes->map(fn($mk) => ['value' => $mk->id, 'label' => $mk->name])->all()" placeholder="—" />
                        @error('form.vehicle_make_id') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div><label class="text-xs text-stone-400">{{ __('messages.admin.model') }}</label>
                        <x-admin.select wire:model="form.vehicle_model_id" :options="$formModels->map(fn($md) => ['value' => $md->id, 'label' => $md->name])->all()" placeholder="{{ empty($form['vehicle_make_id']) ? __('messages.admin.pick_make_first') : '—' }}" />
                        @error('form.vehicle_model_id') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div><label class="text-xs text-stone-400">{{ __('messages.admin.year_from') }}</label><input type="number"
                            wire:model="form.year_from"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"></div>
                    <div><label class="text-xs text-stone-400">{{ __('messages.admin.year_to') }}</label><input type="number" wire:model="form.year_to"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"></div>
                    <div><label class="text-xs text-stone-400">{{ __('messages.admin.trim_ar') }}</label><input
                            wire:model="form.translations.ar.trim"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"></div>
                    <div><label class="text-xs text-stone-400">{{ __('messages.admin.trim_en') }}</label><input
                            wire:model="form.translations.en.trim"
                            class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"></div>
                    <div class="sm:col-span-2">
                        <label class="text-xs text-stone-400">{{ __('messages.admin.tire_sizes') }}
                            <a href="{{ route('admin.tire-sizes.index') }}" class="text-yellow-500 hover:underline ms-2" wire:navigate>{{ __('messages.admin.tire_specs.manage') }}</a></label>
                        <x-admin.select wire:model="form.tire_size_ids" :multiple="true" :options="$tireSizeOptions" :searchable="true"
                            placeholder="{{ __('messages.admin.tire_specs.select') }}" />
                        <p class="text-[11px] text-stone-500 mt-1">{{ __('messages.admin.tire_sizes_hint') }}</p>
                        @error('form.tire_size_ids') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <label class="flex items-center gap-2 mt-6"><input type="checkbox" wire:model="form.is_active"
                            class="rounded bg-stone-800 text-yellow-500"> {{ __('messages.admin.active') }}</label>
                </div>
                <div class="flex justify-end gap-2 pt-2 border-t border-stone-800">
                    <button wire:click="$set('showForm', false)"
                        class="px-4 py-2 rounded-lg bg-stone-800 text-sm">{{ __('messages.admin.cancel') }}</button>
                    @canany(['vehicles.create', 'vehicles.update'])
<button wire:click="save"
                        class="px-4 py-2 rounded-lg bg-yellow-500 text-stone-950 font-bold text-sm">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>