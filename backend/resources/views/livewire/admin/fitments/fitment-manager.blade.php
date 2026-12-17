<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.fitments') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('fitments.create')
                <button type="button" wire:click="$set('showImport', true)" class="adm-btn adm-btn-ghost"><x-admin.icon name="upload" /> {{ __('messages.admin.fitment_import.title') }}</button>
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="makeId" :options="$makes->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" :placeholder="__('messages.admin.all_makes')" class="w-44" />
                <x-admin.select wire:model.live="modelId" :options="$models->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" :placeholder="__('messages.admin.all_models')" class="w-44" />
                <x-admin.select wire:model.live="productFilter" :options="$products->map(fn($x) => ['value' => $x->id, 'label' => $x->sku])->all()" :searchable="true" :placeholder="__('messages.admin.all_products')" class="w-44" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.vehicle') }}</th>
                    <th>{{ __('messages.admin.product') }}</th>
                    <th>{{ __('messages.admin.years') }}</th>
                    <th>{{ __('messages.admin.flags') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $f)
                    <tr>
                        <td class="text-muted">{{ $f->id }}</td>
                        <td>{{ $f->vehicle?->make?->name }}
                            {{ optional(optional($f->vehicle)->model)->name }}
                        </td>
                        <td class="font-bold">{{ optional(optional($f->product)->brand)->name }}
                            {{ optional($f->product)->sku }}
                        </td>
                        <td class="text-muted">{{ $f->year_from }}{{ $f->year_to ? ' – ' . $f->year_to : '' }}
                        </td>
                        <td class="text-xs">
                            @if ($f->is_oem) <span
                            class="adm-badge adm-badge-green">{{ __('messages.admin.oem') }}</span> @endif
                            @if ($f->is_alternative) <span
                            class="adm-badge adm-badge-blue">{{ __('messages.admin.alt') }}</span> @endif
                            @if ($f->is_excluded) <span
                            class="adm-badge adm-badge-red">{{ __('messages.admin.excl') }}</span> @endif
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('fitments.update')
<button wire:click="edit({{ $f->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('fitments.delete')
<button wire:click="confirmDelete({{ $f->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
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
                    <div class="sm:col-span-2"><label class="adm-label">{{ __('messages.admin.vehicle') }}</label>
                        <x-admin.select wire:model="form.vehicle_id" :options="$vehicles->map(fn($v) => ['value' => $v->id, 'label' => optional($v->make)->name . ' ' . optional($v->model)->name . ' ' . $v->year_from . ($v->year_to ? '-' . $v->year_to : '')])->all()" placeholder="—" />
                    </div>
                    <div class="sm:col-span-2"><label class="adm-label">{{ __('messages.admin.product_tire') }}</label>
                        <x-admin.select wire:model="form.product_id" :options="$products->map(fn($p) => ['value' => $p->id, 'label' => $p->sku . ' – ' . optional($p->brand)->name . ' – ' . $p->name])->all()" placeholder="—" />
                    </div>
                    <div><label class="adm-label" for="f-form.year_from">{{ __('messages.admin.year_from') }}</label><input id="f-form.year_from" type="number"
                            wire:model="form.year_from"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.year_to">{{ __('messages.admin.year_to') }}</label><input id="f-form.year_to" type="number" wire:model="form.year_to"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.trim">{{ __('messages.admin.trim') }}</label><input id="f-form.trim" wire:model="form.trim"
                            class="adm-input w-full"></div>
                    <div></div>
                    <div><label class="adm-label" for="f-form.translations.ar.notes">{{ __('messages.admin.notes_ar') }}</label><textarea id="f-form.translations.ar.notes"
                            wire:model="form.translations.ar.notes" rows="2"
                            class="adm-input w-full"></textarea>
                    </div>
                    <div><label class="adm-label" for="f-form.translations.en.notes">{{ __('messages.admin.notes_en') }}</label><textarea id="f-form.translations.en.notes"
                            wire:model="form.translations.en.notes" rows="2"
                            class="adm-input w-full"></textarea>
                    </div>
                    <div class="sm:col-span-2 flex flex-wrap gap-4">
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_oem"
                                class="adm-check"> {{ __('messages.admin.oem') }}</label>
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_alternative"
                                class="adm-check"> {{ __('messages.admin.alternative') }}</label>
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_excluded"
                                class="adm-check"> {{ __('messages.admin.excluded') }}</label>
                    </div>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['fitments.create', 'fitments.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
    @if ($showImport)
        <div class="adm-overlay" wire:click.self="$set('showImport', false)">
            <div class="adm-modal max-w-2xl" role="dialog" aria-modal="true" aria-label="{{ __('messages.admin.fitment_import.title') }}">
                <div class="adm-modal-head"><h3>{{ __('messages.admin.fitment_import.title') }}</h3>
                    <button type="button" class="adm-icon-btn" wire:click="$set('showImport', false)" aria-label="{{ __('messages.admin.cancel') }}"><x-admin.icon name="x" /></button></div>
                <div class="adm-modal-body space-y-4">
                    <p class="text-sm text-muted">{{ __('messages.admin.fitment_import.hint') }}</p>
                    <button type="button" wire:click="downloadImportTemplate" class="adm-btn adm-btn-ghost"><x-admin.icon name="download" /> {{ __('messages.admin.fitment_import.template') }}</button>
                    <input type="file" accept=".xlsx,.xls,.csv" wire:model="importFile" class="adm-file" aria-label="{{ __('messages.admin.fitment_import.title') }}">
                    <p wire:loading wire:target="importFile" class="text-sm text-muted">{{ __('messages.admin.uploading') }}</p>
                    @error('importFile') <p class="adm-error">{{ $message }}</p> @enderror
                    @if ($importCheck)
                        <p class="font-bold">{{ __('messages.admin.fitment_import.check', ['rows' => $importCheck['rows'], 'errors' => count($importCheck['errors'])]) }}</p>
                        @if ($importCheck['errors'])
                            <ul class="max-h-56 overflow-y-auto text-sm space-y-1 adm-well p-3">
                                @foreach ($importCheck['errors'] as $n => $error) <li><span class="text-muted tabular-nums">{{ __('messages.admin.fitment_import.row', ['n' => $n]) }}</span> {{ $error }}</li> @endforeach
                            </ul>
                        @endif
                    @endif
                </div>
                <div class="adm-modal-foot">
                    <button type="button" class="adm-btn adm-btn-ghost" wire:click="$set('showImport', false)">{{ __('messages.admin.cancel') }}</button>
                    <button type="button" class="adm-btn adm-btn-primary" wire:click="import" wire:loading.attr="disabled" wire:target="import,importFile" @disabled(!($importCheck['rows'] ?? 0))>{{ __('messages.admin.fitment_import.run') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
