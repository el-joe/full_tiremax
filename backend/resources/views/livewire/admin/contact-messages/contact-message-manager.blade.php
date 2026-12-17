@php
    $statusClasses = [
        'new' => 'bg-orange-500/20 text-orange-400',
        'read' => 'bg-sky-500/20 text-sky-400',
        'replied' => 'bg-emerald-500/20 text-emerald-400',
        'archived' => 'bg-stone-500/20 text-stone-400',
    ];
@endphp
<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.contact_messages') }}</h2>
            </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$messages->total()">
                <x-admin.select wire:model.live="status" :options="[['value' => 'new', 'label' => __('messages.admin.new')], ['value' => 'read', 'label' => __('messages.admin.read')], ['value' => 'replied', 'label' => __('messages.admin.replied')], ['value' => 'archived', 'label' => __('messages.admin.archived')]]" :searchable="false" placeholder="{{ __('messages.admin.status') }}" class="w-36" />
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th class="cursor-pointer" wire:click="sort('name')">{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.phone') }}</th>
                    <th>{{ __('messages.admin.contact_subject') }}</th>
                    <th class="cursor-pointer" wire:click="sort('status')">{{ __('messages.admin.status') }}</th>
                    <th class="cursor-pointer" wire:click="sort('created_at')">{{ __('messages.admin.date') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($messages as $m)
                    <tr class="hover:bg-subtle {{ $m->status === 'new' ? 'font-semibold' : '' }}">
                        <td class="text-ink">{{ $m->name }}</td>
                        <td class="text-muted" dir="ltr"><bdi dir="ltr">{{ $m->phone }}</bdi></td>
                        <td class="text-muted max-w-xs truncate" title="{{ $m->subject }}">{{ \Illuminate\Support\Str::limit($m->subject, 60) }}</td>
                        <td>
                            <span class="adm-badge {{ $statusClasses[$m->status] ?? $statusClasses['archived'] }}">{{ __('messages.admin.' . $m->status) }}</span>
                        </td>
                        <td class="text-muted"><bdi dir="ltr">{{ $m->created_at->format('Y-m-d H:i') }}</bdi></td>
                        <td class="text-end whitespace-nowrap"><div class="adm-actions">
                            <button wire:click="view({{ $m->id }})" class="adm-icon-btn" title="{{ __('messages.admin.view') }}" aria-label="{{ __('messages.admin.view') }}"><x-admin.icon name="eye" /></button>
                            @can('contact_messages.delete')
                                <button wire:click="confirmDelete({{ $m->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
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
        <div class="p-3">{{ $messages->links() }}</div>
    </div>

    {{-- Detail modal --}}
    @if ($viewing)
        <div class="adm-overlay" wire:click.self="closeView">
            <div class="adm-modal max-w-2xl space-y-5">
                <div class="flex items-center justify-between">
                    <h3 class="text-lg font-bold">{{ $viewing->subject }}</h3>
                    <button type="button" wire:click="closeView" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>

                <div class="grid sm:grid-cols-2 gap-3 text-sm">
                    <div>
                        <div class="text-xs text-muted">{{ __('messages.admin.name') }}</div>
                        <div class="text-ink">{{ $viewing->name }}</div>
                    </div>
                    <div>
                        <div class="text-xs text-muted">{{ __('messages.admin.phone') }}</div>
                        <div class="text-ink" dir="ltr"><bdi dir="ltr">{{ $viewing->phone }}</bdi></div>
                    </div>
                    <div>
                        <div class="text-xs text-muted">{{ __('messages.admin.date') }}</div>
                        <div class="text-ink"><bdi dir="ltr">{{ $viewing->created_at->format('Y-m-d H:i') }}</bdi></div>
                    </div>
                    <div>
                        <div class="text-xs text-muted">{{ __('messages.admin.status') }}</div>
                        <span class="adm-badge {{ $statusClasses[$viewing->status] ?? $statusClasses['archived'] }}">{{ __('messages.admin.' . $viewing->status) }}</span>
                    </div>
                    @if ($viewing->customer)
                        <div>
                            <div class="text-xs text-muted">{{ __('messages.admin.from_customer') }}</div>
                            <div class="text-ink">{{ $viewing->customer->name }}</div>
                        </div>
                    @endif
                    @if ($viewing->ip_address)
                        <div>
                            <div class="text-xs text-muted">{{ __('messages.admin.ip_address') }}</div>
                            <div class="text-ink" dir="ltr">{{ $viewing->ip_address }}</div>
                        </div>
                    @endif
                </div>

                <div>
                    <div class="text-xs text-muted mb-1">{{ __('messages.admin.message') }}</div>
                    <div class="bg-subtle rounded-lg p-3 text-sm text-ink whitespace-pre-line break-words">{{ $viewing->message }}</div>
                </div>

                @can('contact_messages.manage')
                    <div>
                        <div class="text-xs text-muted mb-1">{{ __('messages.admin.mark_as') }}</div>
                        <div class="flex gap-2 flex-wrap">
                            @foreach (\App\Models\ContactMessage::STATUSES as $s)
                                <button wire:click="setStatus({{ $viewing->id }}, '{{ $s }}')"
                                    class="adm-chip {{ $viewing->status === $s ? 'is-on' : '' }}">{{ __('messages.admin.' . $s) }}</button>
                            @endforeach
                        </div>
                    </div>

                    <div>
                        <label class="adm-label" for="f-adminNotes">{{ __('messages.admin.admin_notes') }}</label>
                        <textarea id="f-adminNotes" wire:model="adminNotes" rows="3"
                            class="adm-input w-full mt-1"></textarea>
                        @error('adminNotes') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                @else
                    @if ($viewing->admin_notes)
                        <div>
                            <div class="text-xs text-muted mb-1">{{ __('messages.admin.admin_notes') }}</div>
                            <div class="text-sm text-ink whitespace-pre-line">{{ $viewing->admin_notes }}</div>
                        </div>
                    @endif
                @endcan

                <div class="flex justify-end gap-2">
                    <button wire:click="closeView" class="adm-btn adm-btn-ghost">{{ __('messages.admin.close') }}</button>
                    @can('contact_messages.manage')
                        <button wire:click="saveNotes" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                    @endcan
                </div>
            </div>
        </div>
    @endif
</div>
