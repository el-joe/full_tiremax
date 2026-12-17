<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.customers') }}</h2>
            </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="statusFilter" :options="[['value' => 'active', 'label' => __('messages.admin.active')], ['value' => 'inactive', 'label' => __('messages.admin.inactive')], ['value' => 'banned', 'label' => __('messages.admin.banned')]]" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-36" />
                <x-admin.select wire:model.live="hasOrders" :options="[['value' => 'yes', 'label' => __('messages.admin.has_orders')], ['value' => 'no', 'label' => __('messages.admin.no_orders')]]" :searchable="false" placeholder="{{ __('messages.admin.orders') }}" class="w-36" />
                <x-admin.select wire:model.live="localeFilter" :options="[['value' => 'ar', 'label' => __('messages.admin.arabic')], ['value' => 'en', 'label' => __('messages.admin.english')]]" :searchable="false" placeholder="{{ __('messages.admin.locale') }}" class="w-28" />
                <x-admin.date-range from="registeredFrom" to="registeredTo" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.phone') }}</th>
                    <th>{{ __('messages.admin.email') }}</th>
                    <th>{{ __('messages.admin.orders') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.daftra') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $c)
                    <tr>
                        <td class="text-muted">{{ $c->id }}</td>
                        <td class="font-bold">{{ $c->name }}</td>
                        <td><bdi dir="ltr">{{ $c->phone }}</bdi></td>
                        <td class="text-muted">{{ $c->email }}</td>
                        <td>{{ $c->orders_count }}</td>
                        <td>@can('customers.update')
<button wire:click="toggleActive({{ $c->id }})"
                                class="adm-badge {{ $c->is_active ? 'adm-badge-green' : 'bg-subtle' }}">{{ $c->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}</button>
@endcan
                        </td>
                        <td>
                            @if ($c->daftra_id)
                                <span class="adm-badge adm-badge-green font-mono">#{{ $c->daftra_id }}</span>
                            @else
                                <span class="text-muted text-xs">—</span>
                            @endif
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            <button wire:click="view({{ $c->id }})" class="adm-icon-btn" title="{{ __('messages.admin.view') }}" aria-label="{{ __('messages.admin.view') }}"><x-admin.icon name="eye" /></button>
                            @can('customers.update')
<button wire:click="linkGuestOrders({{ $c->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.link_guest_orders') }}</button>
@endcan
                            @can('customers.delete')
<button wire:click="confirmDelete({{ $c->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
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
            <div
                class="adm-modal max-w-3xl space-y-4">
                <div class="adm-modal-head">
                    <div>
                        <h3 class="text-lg font-bold text-gold-ink">{{ $viewing->name }}</h3>
                        <p class="text-xs text-muted">{{ __('messages.admin.joined') }} <bdi dir="ltr">{{ $viewing->created_at->format('Y-m-d') }}</bdi></p>
                    </div>
                    <button type="button" wire:click="close" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>

                <div class="grid sm:grid-cols-2 gap-4 text-sm">
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.contact') }}</div>
                        <div class="font-bold"><bdi dir="ltr">{{ $viewing->phone }}</bdi></div>
                        <div class="text-xs text-muted">{{ $viewing->email }}</div>
                    </div>
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.locale_address') }}</div>
                        <div>{{ strtoupper($viewing->locale) }}</div>
                        <div class="text-xs text-muted">{{ $viewing->address }}</div>
                    </div>
                </div>

                <div class="grid grid-cols-2 gap-3 text-sm">
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.total_orders') }}</div>
                        <div class="font-bold">{{ $viewing->total_orders }}</div>
                    </div>
                    <div class="bg-gold/20 rounded-lg p-2">
                        <div class="text-xs text-gold-ink">{{ __('messages.admin.total_spent') }}</div>
                        <div class="font-bold">{{ number_format($viewing->total_spent ?? 0) }} {{ __('messages.admin.currency') }}</div>
                    </div>
                </div>

                <div>
                    <h4 class="font-bold mb-2 text-ink">{{ __('messages.admin.recent_orders') }}</h4>
                    <div class="bg-subtle rounded-lg divide-y divide-line">
                        @forelse ($viewing->orders as $o)
                            <a href="{{ route('admin.orders.index', ['q' => $o->reference]) }}"
                                class="flex justify-between p-3 text-sm hover:bg-subtle">
                                <div>
                                    <div class="font-mono text-gold-ink">{{ $o->reference }}</div>
                                    <div class="text-xs text-muted"><bdi dir="ltr">{{ $o->created_at->format('Y-m-d H:i') }}</bdi></div>
                                </div>
                                <div class="text-end">
                                    <div class="font-bold">{{ number_format($o->total) }} {{ __('messages.admin.currency') }}</div>
                                    <x-admin.status :value="$o->status" :label="__('notifications.order_statuses.'.$o->status)" />
                                </div>
                            </a>
                        @empty
                            <div class="p-3 text-center text-muted text-sm">{{ __('messages.admin.no_orders') }}</div>
                        @endforelse
                    </div>
                </div>

                <div>
                    <h4 class="font-bold mb-2 text-ink">{{ __('messages.admin.recent_bookings') }}</h4>
                    <div class="bg-subtle rounded-lg divide-y divide-line">
                        @forelse ($viewing->bookings as $b)
                            <div class="flex justify-between p-3 text-sm">
                                <div>
                                    <div class="font-mono text-gold-ink">{{ $b->reference }}</div>
                                    <div class="text-xs text-muted">{{ optional($b->service)->name }}</div>
                                </div>
                                <div class="text-end">
                                    <div class="text-xs text-muted"><bdi dir="ltr">{{ optional($b->scheduled_at)->format('Y-m-d H:i') }}</bdi></div>
                                    <x-admin.status :value="$b->status" :label="__('notifications.booking_statuses.'.$b->status)" />
                                </div>
                            </div>
                        @empty
                            <div class="p-3 text-center text-muted text-sm">{{ __('messages.admin.no_bookings') }}</div>
                        @endforelse
                    </div>
                </div>

                <div>
                    <div class="flex items-center justify-between gap-3 mb-2">
                        <h4 class="font-bold text-ink">{{ __('messages.admin.automation.customer_messages') }}</h4>
                        @can('customers.update')
                            <label class="flex items-center gap-2 text-sm cursor-pointer"><input type="checkbox" role="switch" class="adm-switch" @checked(! $followUpsOff) wire:click="toggleFollowUps({{ $viewing->id }})"> {{ __('messages.admin.automation.customer_switch') }}</label>
                        @endcan
                    </div>
                    <div class="bg-subtle rounded-lg divide-y divide-line">
                        @forelse ($waLogs as $log)
                            <div class="flex justify-between items-center gap-3 p-3 text-sm">
                                <div class="min-w-0"><div class="font-bold">{{ \Illuminate\Support\Facades\Lang::has('messages.admin.whatsapp_templates.' . $log->template_key) ? __('messages.admin.whatsapp_templates.' . $log->template_key . '.name') : $log->template_key }}</div>
                                    <div class="text-xs text-muted"><bdi dir="ltr">{{ $log->created_at->format('Y-m-d H:i') }}</bdi></div></div>
                                <span class="adm-badge {{ ['sent' => 'adm-badge-green', 'failed' => 'adm-badge-red'][$log->status] ?? 'adm-badge-gray' }}">{{ __('messages.admin.wa_status.' . $log->status) }}</span>
                            </div>
                        @empty
                            <div class="p-3 text-center text-muted text-sm">{{ __('messages.admin.no_data') }}</div>
                        @endforelse
                    </div>
                </div>

                <div>
                    <h4 class="font-bold mb-2 text-ink">{{ __('messages.admin.audit_logs') }}</h4>
                    <div class="bg-subtle rounded-lg divide-y divide-line">
                        @forelse ($auditLogs as $log)
                            <div class="flex justify-between p-3 text-sm">
                                <div>
                                    <div class="font-mono text-gold-ink">{{ $log->action }}</div>
                                    <div class="text-xs text-muted">{{ optional($log->admin)->name ?? __('messages.admin.system') }}</div>
                                </div>
                                <div class="text-end text-xs text-muted"><bdi dir="ltr">{{ $log->created_at->format('Y-m-d H:i') }}</bdi></div>
                            </div>
                        @empty
                            <div class="p-3 text-center text-muted text-sm">{{ __('messages.admin.no_audit_entries') }}</div>
                        @endforelse
                    </div>
                </div>

                <div class="border-t border-line pt-3 flex items-center gap-3">
                    @can('customers.update')
<button wire:click="toggleActive({{ $viewing->id }})"
                        class="adm-badge {{ $viewing->is_active ? 'adm-badge-green' : 'bg-subtle' }}">
                        {{ $viewing->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                    </button>
@endcan
                    @can('customers.ban')
<button wire:click="toggleBanned({{ $viewing->id }})"
                        class="adm-badge {{ $viewing->is_banned ? 'adm-badge-red' : 'bg-subtle' }}">
                        {{ $viewing->is_banned ? __('messages.admin.unban') : __('messages.admin.ban') }}
                    </button>
@endcan
                </div>
            </div>
        </div>
    @endif
</div>