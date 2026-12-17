<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.brands') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('brands.create')
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}
            </button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$brands->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.slug') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.daftra') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($brands as $b)
                    <tr>
                        <td class="text-muted">{{ $b->id }}</td>
                        <td class="font-bold text-ink">{{ $b->name }}</td>
                        <td class="text-muted">{{ $b->slug }}</td>
                        <td>
                            <span
                                class="adm-badge {{ $b->is_active ? 'adm-badge-green' : 'adm-badge-gray' }}">
                                {{ $b->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </span>
                        </td>
                        <td>
                            @if ($b->daftra_id)
                                <span class="adm-badge adm-badge-green font-mono">#{{ $b->daftra_id }}</span>
                            @else
                                <span class="text-muted text-xs">—</span>
                            @endif
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('brands.update')
<button wire:click="edit({{ $b->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('brands.delete')
<button wire:click="confirmDelete({{ $b->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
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
        <div class="p-3">{{ $brands->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-2xl space-y-4">
                <div class="adm-modal-head">
                    <h3 class="text-lg font-bold">
                        {{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}</h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div>
                        <label class="adm-label" for="f-form.translations.ar.name">{{ __('messages.admin.name') }}
                            ({{ __('messages.admin.arabic') }})</label>
                        <input id="f-form.translations.ar.name" wire:model="form.translations.ar.name"
                            class="adm-input w-full">
                        @error('form.translations.ar.name') <p class="adm-error">{{ $message }}</p>
                        @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.translations.en.name">{{ __('messages.admin.name') }}
                            ({{ __('messages.admin.english') }})</label>
                        <input id="f-form.translations.en.name" wire:model="form.translations.en.name"
                            class="adm-input w-full">
                        @error('form.translations.en.name') <p class="adm-error">{{ $message }}</p>
                        @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.slug">{{ __('messages.admin.slug') }}</label>
                        <input dir="ltr" id="f-form.slug" wire:model="form.slug"
                            class="adm-input w-full">
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.country">{{ __('messages.admin.country') }}</label>
                        <input id="f-form.country" wire:model="form.country"
                            class="adm-input w-full">
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.sort_order">{{ __('messages.admin.sort_order') }}</label>
                        <input id="f-form.sort_order" type="number" wire:model="form.sort_order"
                            class="adm-input w-full">
                    </div>
                    @foreach (['logo' => 'logoFile', 'card_banner' => 'bannerFile'] as $field => $file)
                        <div class="sm:col-span-2">
                            <label class="adm-label">{{ __('messages.admin.brand_' . $field) }}</label>
                            <div class="mt-1 flex items-start gap-4">
                                @if ($this->{$file})
                                    <img src="{{ $this->{$file}->temporaryUrl() }}" class="h-16 max-w-[240px] rounded-lg object-contain bg-white border border-line">
                                @elseif (!empty($form[$field]))
                                    <div class="relative">
                                        <img src="{{ asset('storage/' . $form[$field]) }}" class="h-16 max-w-[240px] rounded-lg object-contain bg-white border border-line">
                                        <button type="button" wire:click="removeImage('{{ $field }}')" class="adm-remove">×</button>
                                    </div>
                                @endif
                                <div class="flex-1">
                                    <input type="file" wire:model="{{ $file }}" accept="image/*" class="adm-file">
                                    <p class="text-xs text-muted mt-1">{{ __('messages.admin.brand_' . $field . '_help') }}</p>
                                    @error($file) <p class="adm-error">{{ $message }}</p> @enderror
                                </div>
                            </div>
                        </div>
                    @endforeach
                    <label class="flex items-center gap-2 mt-6">
                        <input type="checkbox" wire:model="form.is_active"
                            class="adm-check">
                        <span class="text-sm">{{ __('messages.admin.active') }}</span>
                    </label>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['brands.create', 'brands.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>