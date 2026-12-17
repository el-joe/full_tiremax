<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <div>
            <h2 class="text-2xl font-bold">{{ __('messages.admin.tire_specs.titles.sizes') }}</h2>
            <p class="text-xs text-muted mt-1">{{ __('messages.admin.tire_specs.sizes_hint') }}</p>
        </div>
        <div class="flex gap-2 flex-wrap items-center">
            @can('tire_specs.create')
                <button wire:click="openCreate" class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
            @endcan
        </div>
    </div>

    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$sizes->total()">
        <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
    </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.tire_specs.size') }}</th>
                    <th>{{ __('messages.admin.vehicles') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($sizes as $s)
                    <tr wire:key="size-{{ $s->id }}">
                        <td class="font-bold text-ink text-base" dir="ltr">{{ $s->label }}</td>
                        <td class="text-muted">{{ $vehicleCounts["{$s->width}/{$s->aspect_ratio}/{$s->rim_diameter}"] ?? 0 }}</td>
                        <td>
                            <button type="button" wire:click="toggleActive({{ $s->id }})" @cannot('tire_specs.update') disabled @endcannot
                                class="adm-badge {{ $s->is_active ? 'adm-badge-green' : 'adm-badge-gray' }}">
                                {{ $s->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </button>
                        </td>
                        <td class="text-end whitespace-nowrap"><div class="adm-actions">
                            @can('tire_specs.update')<button wire:click="edit({{ $s->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>@endcan
                            @can('tire_specs.delete')<button wire:click="confirmDelete({{ $s->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr><td colspan="4"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $sizes->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay" wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-xl space-y-4">
                <div class="adm-modal-head">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }} · {{ __('messages.admin.tire_specs.titles.sizes') }}</h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>
                <div class="grid sm:grid-cols-3 gap-3">
                    @foreach (['width' => 'width', 'aspect_ratio' => 'aspect_ratio', 'rim_diameter' => 'rim_diameter'] as $field => $type)
                        <div>
                            <label class="adm-label">{{ __('messages.admin.tire_specs.fields.' . $type) }}</label>
                            <x-admin.select wire:model="form.{{ $field }}" :searchable="true" :nullable="false"
                                :options="collect($choices[$field])->map(fn ($l, $v) => ['value' => (string) $v, 'label' => $field === 'rim_diameter' ? 'R' . $l : $l])->values()->all()" />
                            @error("form.$field") <p class="adm-error">{{ $message }}</p> @enderror
                        </div>
                    @endforeach
                </div>
                <label class="flex items-center gap-2">
                    <input type="checkbox" wire:model="form.is_active" class="adm-check">
                    <span class="text-sm">{{ __('messages.admin.active') }}</span>
                </label>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)" class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    <button wire:click="save" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
