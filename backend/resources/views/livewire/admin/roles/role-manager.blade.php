@php $allActions = collect($groups)->flatten()->unique()->values(); @endphp
<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.roles') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('roles.create')
            <button wire:click="openCreate" class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
            @endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$roles->total()">
                
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.permissions_count') }}</th>
                    <th>{{ __('messages.admin.admins_count') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($roles as $r)
                    <tr wire:key="role-{{ $r->id }}">
                        <td class="font-bold text-ink">{{ $r->name }}
                            @if ($r->name === 'super-admin')<span class="adm-badge ms-2 adm-badge-gray">{{ __('messages.admin.system') }}</span>@endif</td>
                        <td class="text-muted">{{ $r->name === 'super-admin' ? __('messages.admin.all') : $r->permissions_count }}</td>
                        <td class="text-muted">{{ $counts[$r->id] ?? 0 }}</td>
                        <td class="text-end"><div class="adm-actions">
                            @if ($r->name !== 'super-admin')
                                @can('roles.update')
                                <button wire:click="edit({{ $r->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
                                @endcan
                                @can('roles.delete')
                                <button wire:click="confirmDelete({{ $r->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
                                @endcan
                            @endif
                        </div></td>
                    </tr>
                @empty
                    <tr><td colspan="4"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $roles->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay" wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-6xl space-y-4">
                <div class="adm-modal-head">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}</h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>
                <div>
                    <label class="adm-label">{{ __('messages.admin.name') }} <span class="text-muted">({{ __('messages.admin.role_name_hint') }})</span></label>
                    <input wire:model="name" class="adm-input w-full">
                    @error('name') <p class="adm-error">{{ $message }}</p> @enderror
                </div>
                <div class="overflow-x-auto">
                    <div class="adm-table-wrap"><table class="adm-table">
                        <thead>
                            <tr>
                                <th class="px-2">{{ __('messages.admin.module') }}</th>
                                <th class="px-2">{{ __('messages.admin.select_all') }}</th>
                                @foreach ($allActions as $act)
                                    <th class="px-2"><button type="button" wire:click="toggleColumn('{{ $act }}')" class="hover:text-ink">{{ __('messages.admin.perm_actions.' . $act) }}</button></th>
                                @endforeach
                            </tr>
                        </thead>
                        <tbody>
                            @foreach ($groups as $module => $actions)
                                <tr wire:key="m-{{ $module }}">
                                    <td class="px-2 font-bold text-ink">{{ __('messages.admin.perm_modules.' . $module) }}</td>
                                    <td class="px-2 text-center"><button type="button" wire:click="toggleRow('{{ $module }}')" class="text-gold-ink hover:underline">{{ __('messages.admin.select_all') }}</button></td>
                                    @foreach ($allActions as $act)
                                        <td class="px-2 text-center">
                                            @if (in_array($act, $actions))
                                                <input type="checkbox" wire:model="permissions" value="{{ $module.'.'.$act }}" class="adm-check">
                                            @endif
                                        </td>
                                    @endforeach
                                </tr>
                            @endforeach
                        </tbody>
                    </table></div>
                    @error('permissions.*') <p class="adm-error">{{ $message }}</p> @enderror
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)" class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['roles.create', 'roles.update'])
                    <button wire:click="save" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                    @endcanany
                </div>
            </div>
        </div>
    @endif
</div>
