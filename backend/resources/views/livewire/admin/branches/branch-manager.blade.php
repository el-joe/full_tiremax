<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.branches') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('branches.create')
<button wire:click="openCreate"
                class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
                <x-admin.select wire:model.live="mainFilter" :options="[['value' => '1', 'label' => __('messages.admin.yes')], ['value' => '0', 'label' => __('messages.admin.no')]]" :searchable="false" placeholder="{{ __('messages.admin.is_main') }}?" class="w-36" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.code') }}</th>
                    <th>{{ __('messages.admin.phone') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $b)
                    <tr>
                        <td class="text-muted">{{ $b->id }}</td>
                        <td class="font-bold">{{ $b->name }}</td>
                        <td class="text-muted">{{ $b->code }}</td>
                        <td><bdi dir="ltr">{{ $b->phone }}</bdi></td>
                        <td><span
                                class="adm-badge {{ $b->is_active ? 'adm-badge-green' : 'bg-subtle' }}">{{ $b->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}</span>
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('branches.update')
<button wire:click="edit({{ $b->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('branches.delete')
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
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-3xl space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}
                </h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div><label class="adm-label" for="f-form.translations.ar.name">{{ __('messages.admin.name_ar') }}</label><input id="f-form.translations.ar.name"
                            wire:model="form.translations.ar.name"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.en.name">{{ __('messages.admin.name_en') }}</label><input id="f-form.translations.en.name"
                            wire:model="form.translations.en.name"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.ar.address">{{ __('messages.admin.address_ar') }}</label><input id="f-form.translations.ar.address"
                            wire:model="form.translations.ar.address"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.en.address">{{ __('messages.admin.address_en') }}</label><input id="f-form.translations.en.address"
                            wire:model="form.translations.en.address"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.code">{{ __('messages.admin.code') }}</label><input dir="ltr" id="f-form.code" wire:model="form.code"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.phone">{{ __('messages.admin.phone') }}</label><input dir="ltr" id="f-form.phone" wire:model="form.phone"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.email">{{ __('messages.admin.email') }}</label><input dir="ltr" id="f-form.email" wire:model="form.email"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.default_capacity">{{ __('messages.admin.default_capacity') }}</label><input id="f-form.default_capacity" type="number"
                            wire:model="form.default_capacity"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.latitude">{{ __('messages.admin.latitude') }}</label><input dir="ltr" id="f-form.latitude" wire:model="form.latitude"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.longitude">{{ __('messages.admin.longitude') }}</label><input dir="ltr" id="f-form.longitude" wire:model="form.longitude"
                            class="adm-input w-full"></div>
                    <div class="flex flex-col gap-1 mt-2 col-span-2">
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_main"
                                class="adm-check"> {{ __('messages.admin.is_main') }}</label>
                        <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_active"
                                class="adm-check"> {{ __('messages.admin.active') }}</label>
                        <label class="flex items-center gap-2"><input type="checkbox"
                                wire:model="form.auto_confirm_bookings" class="adm-check">
                            {{ __('messages.admin.auto_confirm_bookings') }}</label>
                    </div>
                </div>

                {{-- weekly working hours: drives the dates/time slots customers can book --}}
                <div class="border-t border-line pt-3">
                    <h4 class="font-bold text-ink mb-1">{{ __('messages.admin.working_hours') }}</h4>
                    <p class="text-xs text-muted mb-2">{{ __('messages.admin.working_hours_hint') }}</p>
                    <div class="space-y-2">
                        @foreach (range(0, 6) as $dow)
                            <div class="grid grid-cols-[110px_auto_1fr_1fr_90px] items-center gap-2 text-sm">
                                <span class="font-bold">{{ __('messages.admin.weekdays.' . $dow) }}</span>
                                <label class="flex items-center gap-1 text-xs text-muted">
                                    <input type="checkbox" wire:model.live="form.schedule.{{ $dow }}.is_closed"
                                        class="adm-check"> {{ __('messages.admin.closed') }}
                                </label>
                                <input type="time" wire:model="form.schedule.{{ $dow }}.opens_at"
                                    @disabled($form['schedule'][$dow]['is_closed'] ?? false)
                                    class="adm-input">
                                <input type="time" wire:model="form.schedule.{{ $dow }}.closes_at"
                                    @disabled($form['schedule'][$dow]['is_closed'] ?? false)
                                    class="adm-input">
                                <input type="number" min="1" wire:model="form.schedule.{{ $dow }}.capacity"
                                    title="{{ __('messages.admin.capacity') }}"
                                    class="adm-input">
                            </div>
                            @error("form.schedule.$dow.hours") <p class="adm-error">{{ $message }}</p> @enderror
                        @endforeach
                    </div>
                </div>

                <div class="border-t border-line pt-3">
                    <h4 class="font-bold text-ink mb-1">{{ __('messages.admin.holidays.title') }}</h4>
                    <p class="text-xs text-muted mb-2">{{ __('messages.admin.holidays.hint') }}</p>
                    <div class="flex flex-wrap items-center gap-2">
                        <input type="date" dir="ltr" min="{{ now()->toDateString() }}" wire:model="newClosedDate" aria-label="{{ __('messages.admin.holidays.title') }}" class="adm-input">
                        <button type="button" wire:click="addClosedDate" class="adm-btn adm-btn-ghost">{{ __('messages.admin.holidays.add') }}</button>
                        @foreach ($form['closed_dates'] ?? [] as $date)
                            <span class="adm-badge adm-badge-gray" wire:key="cd-{{ $date }}">{{ $date }}
                                <button type="button" wire:click="removeClosedDate('{{ $date }}')" aria-label="{{ __('messages.admin.delete') }} {{ $date }}" class="ms-1 text-danger">✕</button></span>
                        @endforeach
                    </div>
                    @error('newClosedDate') <p class="adm-error">{{ $message }}</p> @enderror
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['branches.create', 'branches.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>