<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.bookings') }}</h2>
            </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="statusFilter" :options="collect($statuses)->map(fn($st) => ['value' => $st, 'label' => __('notifications.booking_statuses.'.$st)])->all()" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-40" />
                <x-admin.select wire:model.live="branchFilter" :options="$branches->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_branches') }}" class="w-44" />
                <x-admin.select wire:model.live="serviceFilter" :options="$services->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_services') }}" class="w-44" />
                <x-admin.select wire:model.live="quick" :options="[['value' => 'today', 'label' => __('messages.admin.today')], ['value' => 'tomorrow', 'label' => __('messages.admin.tomorrow')], ['value' => 'week', 'label' => __('messages.admin.this_week')]]" :searchable="false" placeholder="{{ __('messages.admin.any_day') }}" class="w-36" />
                <x-admin.select wire:model.live="customerKind" :options="[['value' => 'registered', 'label' => __('messages.admin.registered')], ['value' => 'guest', 'label' => __('messages.admin.guest')]]" :searchable="false" placeholder="{{ __('messages.admin.all_customers') }}" class="w-40" />
                <x-admin.date-range />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.ref') }}</th>
                    <th>{{ __('messages.admin.customer') }}</th>
                    <th>{{ __('messages.admin.service') }}</th>
                    <th>{{ __('messages.admin.branch') }}</th>
                    <th>{{ __('messages.admin.scheduled') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.daftra') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $b)
                    <tr>
                        <td class="font-mono text-gold-ink">{{ $b->reference }}</td>
                        <td>{{ $b->customer_name ?? $b->customer?->name ?? '—' }} @if ($b->is_guest || !$b->customer_id) <span class="adm-badge adm-badge-amber">{{ __('messages.admin.guest') }}</span> @endif
                            <div class="text-xs text-muted"><bdi dir="ltr">{{ $b->customer_phone ?? $b->customer?->phone }}</bdi></div>
                        </td>
                        <td>{{ optional($b->service)->name }}</td>
                        <td class="text-muted">{{ optional($b->branch)->name }}</td>
                        <td><bdi dir="ltr">{{ optional($b->scheduled_at)->format('Y-m-d H:i') }}</bdi></td>
                        <td>
                            @can('bookings.change_status')
                            <x-admin.select
                                :options="collect($statuses)->map(fn($st) => ['value' => $st, 'label' => __('notifications.booking_statuses.'.$st)])->all()"
                                :value="$b->status"
                                :searchable="false"
                                :nullable="false"
                                class="w-36 text-xs"
                                x-on:select-change="$wire.changeStatus({{ $b->id }}, $event.detail.value)"
                            />
                            @else
                            <span class="text-xs">{{ __('notifications.booking_statuses.'.$b->status) }}</span>
                            @endcan
                        </td>
                        <td>
                            @if ($b->daftra_invoice_id)
                                <span class="adm-badge adm-badge-green font-mono">#{{ $b->daftra_invoice_id }}</span>
                            @else
                                <span class="text-muted text-xs">—</span>
                            @endif
                        </td>
                        <td class="text-end"><div class="adm-actions"><button wire:click="view({{ $b->id }})" class="adm-icon-btn" title="{{ __('messages.admin.view') }}" aria-label="{{ __('messages.admin.view') }}"><x-admin.icon name="eye" /></button>@can('bookings.delete')
<button wire:click="confirmDelete({{ $b->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan</div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    @if ($viewing)
        <div class="adm-overlay" wire:click.self="close">
            <div class="adm-modal max-w-2xl space-y-4">
                <div class="adm-modal-head">
                    <div>
                        <h3 class="text-lg font-bold text-gold-ink">{{ $viewing->reference }}</h3>
                        <p class="text-xs text-muted"><bdi dir="ltr">{{ $viewing->created_at->format('Y-m-d H:i') }}</bdi></p>
                    </div>
                    <button type="button" wire:click="close" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>

                <div class="flex gap-2 border-b border-line pb-2 text-sm">
                    <button wire:click="$set('tab','details')" class="adm-chip {{ $tab === 'details' ? 'is-on' : '' }}">{{ __('messages.admin.details') }}</button>
                    <button wire:click="$set('tab','notifications')" class="adm-chip {{ $tab === 'notifications' ? 'is-on' : '' }}">{{ __('messages.admin.notifications') }}</button>
                </div>
                @if ($tab === 'notifications')
                    @include('livewire.admin.partials.notifications-tab', ['emailLogs' => $emailLogs, 'waLogs' => $waLogs, 'canResend' => auth('admin')->user()?->can('bookings.update')])
                @else
                <div class="grid sm:grid-cols-2 gap-4 text-sm">
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.customer') }}</div>
                        <div class="font-bold">{{ $viewing->customer_name }} @if ($viewing->is_guest || !$viewing->customer_id) <span class="adm-badge adm-badge-amber">{{ __('messages.admin.guest') }}</span> @endif</div>
                        <div class="text-xs"><bdi dir="ltr">{{ $viewing->customer_phone }}</bdi></div>
                        <div class="text-xs text-muted">{{ $viewing->customer_email }}</div>
                    </div>
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.booking') }}</div>
                        <div>{{ optional($viewing->service)->name }} · {{ optional($viewing->branch)->name }}</div>
                        <div class="text-xs text-muted"><bdi dir="ltr">{{ optional($viewing->scheduled_at)->format('Y-m-d H:i') }}</bdi> · {{ __('notifications.booking_statuses.'.$viewing->status) }}</div>
                    </div>
                </div>
                @endif
            </div>
        </div>
    @endif
</div>
