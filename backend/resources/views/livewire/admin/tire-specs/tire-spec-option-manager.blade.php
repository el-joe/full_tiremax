<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <div>
            <h2 class="text-2xl font-bold">{{ __('messages.admin.tire_specs.titles.' . $type) }}</h2>
            <p class="text-xs text-muted mt-1">{{ __('messages.admin.tire_specs.hint') }}</p>
        </div>
        <div class="flex gap-2 flex-wrap items-center">
            @can('tire_specs.create')
                <button wire:click="openCreate" class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}
                </button>
            @endcan
        </div>
    </div>

    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$options->total()">
        <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
    </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.tire_specs.value') }}</th>
                    <th>{{ __('messages.admin.tire_specs.label') }}</th>
                    <th>{{ __('messages.admin.sort_order') }}</th>
                    <th>{{ __('messages.admin.products') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($options as $o)
                    <tr wire:key="opt-{{ $o->id }}">
                        <td class="font-bold text-ink text-base" dir="ltr">{{ $type === 'rim_diameter' ? 'R' . $o->value : $o->value }}</td>
                        <td class="text-muted" dir="ltr">{{ $o->label ?: '—' }}</td>
                        <td class="text-muted">{{ $o->sort_order }}</td>
                        <td class="text-muted">{{ $usage[$o->value] ?? 0 }}</td>
                        <td>
                            <button type="button" wire:click="toggleActive({{ $o->id }})" @cannot('tire_specs.update') disabled @endcannot
                                class="adm-badge {{ $o->is_active ? 'adm-badge-green' : 'adm-badge-gray' }}">
                                {{ $o->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </button>
                        </td>
                        <td class="text-end whitespace-nowrap"><div class="adm-actions">
                            @can('tire_specs.update')
                                <button wire:click="edit({{ $o->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
                            @endcan
                            @can('tire_specs.delete')
                                <button wire:click="confirmDelete({{ $o->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
                            @endcan
                        </div></td>
                    </tr>
                @empty
                    <tr><td colspan="6"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $options->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay" wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-lg space-y-4">
                <div class="adm-modal-head">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }} · {{ __('messages.admin.tire_specs.titles.' . $type) }}</h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div>
                        <label class="adm-label" for="f-form.value">{{ __('messages.admin.tire_specs.value') }}</label>
                        <input id="f-form.value" wire:model="form.value" dir="ltr" class="adm-input w-full"
                            placeholder="{{ ['width' => '205', 'aspect_ratio' => '55', 'rim_diameter' => '16', 'load_index' => '91', 'speed_rating' => 'V'][$type] }}">
                        @error('form.value') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.label">{{ __('messages.admin.tire_specs.label') }} ({{ __('messages.admin.optional') }})</label>
                        <input id="f-form.label" wire:model="form.label" dir="ltr" class="adm-input w-full"
                            placeholder="{{ $type === 'speed_rating' ? 'V — 240 km/h' : '' }}">
                        @error('form.label') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.sort_order">{{ __('messages.admin.sort_order') }}</label>
                        <input id="f-form.sort_order" type="number" wire:model="form.sort_order" class="adm-input w-full">
                    </div>
                    <label class="flex items-center gap-2 mt-6">
                        <input type="checkbox" wire:model="form.is_active" class="adm-check">
                        <span class="text-sm">{{ __('messages.admin.active') }}</span>
                    </label>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)" class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    <button wire:click="save" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
