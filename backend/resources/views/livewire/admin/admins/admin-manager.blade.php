<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.admins') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('admins.create')
            <button wire:click="openCreate" class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
            @endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$admins->total()">
                <select wire:model.live="roleFilter" class="adm-input">
                    <option value="">{{ __('messages.admin.all_roles') }}</option>
                    @foreach ($allRoles as $r)<option value="{{ $r }}">{{ $r }}</option>@endforeach
                </select>
                <select wire:model.live="activeFilter" class="adm-input">
                    <option value="">{{ __('messages.admin.all') }}</option>
                    <option value="1">{{ __('messages.admin.active') }}</option>
                    <option value="0">{{ __('messages.admin.inactive') }}</option>
                </select>
                <select wire:model.live="trashed" class="adm-input">
                    <option value="">{{ __('messages.admin.trashed_none') }}</option>
                    <option value="only">{{ __('messages.admin.trashed_only') }}</option>
                    <option value="with">{{ __('messages.admin.trashed_with') }}</option>
                </select>
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th class="cursor-pointer" wire:click="sort('id')">#</th>
                    <th class="cursor-pointer" wire:click="sort('name')">{{ __('messages.admin.name') }}</th>
                    <th class="cursor-pointer" wire:click="sort('email')">{{ __('messages.admin.email') }}</th>
                    <th>{{ __('messages.admin.roles_label') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th class="cursor-pointer" wire:click="sort('last_login_at')">{{ __('messages.admin.last_login') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($admins as $a)
                    <tr wire:key="admin-{{ $a->id }}">
                        <td class="text-muted">{{ $a->id }}</td>
                        <td><div class="font-bold text-ink">{{ $a->name }}</div><div class="text-xs text-muted"><bdi dir="ltr">{{ $a->phone }}</bdi></div></td>
                        <td class="text-muted">{{ $a->email }}</td>
                        <td>
                            @foreach ($a->roles as $r)
                                <span class="adm-badge adm-badge-amber">{{ $r->name }}</span>
                            @endforeach
                        </td>
                        <td>
                            @if ($a->trashed())
                                <span class="adm-badge adm-badge-red">{{ __('messages.admin.trashed_only') }}</span>
                            @else
                            <span class="adm-badge {{ $a->is_active ? 'adm-badge-green' : 'adm-badge-gray' }}">
                                {{ $a->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </span>
                            @endif
                        </td>
                        <td class="text-muted text-xs"><bdi dir="ltr">{{ $a->last_login_at?->format('Y-m-d H:i') ?? __('messages.admin.never') }}</bdi></td>
                        <td class="text-end"><div class="adm-actions">
                            @if ($a->trashed())
                                @can('admins.delete')
                                <button wire:click="restore({{ $a->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.restore') }}</button>
                                @endcan
                            @else
                                @can('admins.update')
                                <button wire:click="toggleActive({{ $a->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ $a->is_active ? __('messages.admin.inactive') : __('messages.admin.active') }}</button>
                                <button wire:click="edit({{ $a->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
                                @endcan
                                @can('admins.delete')
                                <button wire:click="confirmDelete({{ $a->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
                                @endcan
                            @endif
                        </div></td>
                    </tr>
                @empty
                    <tr><td colspan="7"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $admins->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay" wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-2xl space-y-4">
                <div class="adm-modal-head">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}</h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div>
                        <label class="adm-label" for="f-form.name">{{ __('messages.admin.name') }}</label>
                        <input id="f-form.name" wire:model="form.name" class="adm-input w-full">
                        @error('form.name') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.email">{{ __('messages.admin.email') }}</label>
                        <input dir="ltr" id="f-form.email" wire:model="form.email" type="email" class="adm-input w-full">
                        @error('form.email') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.phone">{{ __('messages.admin.phone') }}</label>
                        <input dir="ltr" id="f-form.phone" wire:model="form.phone" class="adm-input w-full">
                        @error('form.phone') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label">{{ __('messages.admin.password') }} @if ($editingId)<span class="text-muted">({{ __('messages.admin.password_hint') }})</span>@endif</label>
                        <input wire:model="form.password" type="password" autocomplete="new-password" class="adm-input w-full">
                        @error('form.password') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-avatarUpload">{{ __('messages.admin.avatar') }}</label>
                        <input id="f-avatarUpload" type="file" wire:model="avatarUpload" accept="image/*" class="adm-file">
                        @error('avatarUpload') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <label class="flex items-center gap-2 mt-6">
                        <input type="checkbox" wire:model="form.is_active" class="adm-check">
                        <span class="text-sm">{{ __('messages.admin.active') }}</span>
                    </label>
                    @error('form.is_active') <p class="text-danger text-xs sm:col-span-2">{{ $message }}</p> @enderror
                </div>
                <div>
                    <label class="adm-label">{{ __('messages.admin.roles_label') }}</label>
                    <div class="flex flex-wrap gap-3 mt-1">
                        @foreach ($allRoles as $r)
                            <label class="flex items-center gap-2 text-sm">
                                <input type="checkbox" wire:model="form.roles" value="{{ $r }}" class="adm-check">
                                {{ $r }}
                            </label>
                        @endforeach
                    </div>
                    @error('form.roles') <p class="adm-error">{{ $message }}</p> @enderror
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)" class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['admins.create', 'admins.update'])
                    <button wire:click="save" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                    @endcanany
                </div>
            </div>
        </div>
    @endif
</div>
