<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.orders') }}</h2>
            </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="statusFilter" :options="collect($statuses)->map(fn($st) => ['value' => $st, 'label' => __('notifications.order_statuses.'.$st)])->all()" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-40" />
                <x-admin.select wire:model.live="typeFilter" :options="[['value' => 'basra', 'label' => __('messages.admin.basra')], ['value' => 'delivery', 'label' => __('messages.admin.delivery')]]" :searchable="false" placeholder="{{ __('messages.admin.all_types') }}" class="w-36" />
                <x-admin.select wire:model.live="sourceFilter" :options="[['value' => 'website', 'label' => __('messages.admin.source_website')], ['value' => 'daftra', 'label' => __('messages.admin.source_daftra')]]" :searchable="false" placeholder="{{ __('messages.admin.source') }}" class="w-36" />
                <x-admin.select wire:model.live="paymentMethod" :options="[['value' => 'cod', 'label' => __('messages.admin.cod')], ['value' => 'bank_transfer', 'label' => __('messages.admin.bank_transfer')], ['value' => 'installment', 'label' => __('messages.admin.installment')], ['value' => 'paymob', 'label' => __('messages.admin.paymob')]]" :searchable="false" placeholder="{{ __('messages.admin.payment_method') }}" class="w-44" />
                <x-admin.select wire:model.live="paymentStatus" :options="[['value' => 'pending', 'label' => __('messages.admin.pending')], ['value' => 'partial', 'label' => __('messages.admin.partial')], ['value' => 'paid', 'label' => __('messages.admin.paid')], ['value' => 'failed', 'label' => __('messages.admin.failed')], ['value' => 'refunded', 'label' => __('messages.admin.refunded')]]" :searchable="false" placeholder="{{ __('messages.admin.payment_status') }}" class="w-40" />
                <x-admin.select wire:model.live="branchFilter" :options="$branches->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_branches') }}" class="w-44" />
                <x-admin.select wire:model.live="governorateFilter" :options="$governorates->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_governorates') }}" class="w-44" />
                <x-admin.select wire:model.live="customerKind" :options="[['value' => 'registered', 'label' => __('messages.admin.registered')], ['value' => 'guest', 'label' => __('messages.admin.guest')]]" :searchable="false" placeholder="{{ __('messages.admin.all_customers') }}" class="w-40" />
                <x-admin.date-range />
                <input type="number" wire:model.live.debounce.500ms="totalMin" placeholder="{{ __('messages.admin.min_total') }}" class="adm-input w-28"><input type="number" wire:model.live.debounce.500ms="totalMax" placeholder="{{ __('messages.admin.max_total') }}" class="adm-input w-28">
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.ref') }}</th>
                    <th>{{ __('messages.admin.customer') }}</th>
                    <th>{{ __('messages.admin.type') }}</th>
                    <th>{{ __('messages.admin.total') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.date') }}</th>
                    <th>{{ __('messages.admin.daftra') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $o)
                    <tr>
                        <td class="font-mono text-gold-ink">{{ $o->reference }}</td>
                        <td>{{ $o->customer_name }} @if ($o->is_guest || !$o->customer_id) <span class="adm-badge adm-badge-amber">{{ __('messages.admin.guest') }}</span> @endif
                            <div class="text-xs text-muted"><bdi dir="ltr">{{ $o->customer_phone }}</bdi></div>
                        </td>
                        <td class="text-muted">{{ __('messages.admin.'.$o->type) }}</td>
                        <td class="font-bold">{{ number_format($o->total) }} {{ __('messages.admin.currency') }}</td>
                        <td><x-admin.status :value="$o->status" :label="__('notifications.order_statuses.'.$o->status)" /></td>
                        <td class="text-muted text-xs"><bdi dir="ltr">{{ $o->created_at->format('Y-m-d H:i') }}</bdi></td>
                        <td>
                            @if ($o->daftra_invoice_id)
                                @if ($o->daftra_invoice_url)
                                    <a href="{{ $o->daftra_invoice_url }}" target="_blank"
                                        class="adm-badge adm-badge-green font-mono hover:underline">#{{ $o->daftra_invoice_id }}</a>
                                @else
                                    <span class="adm-badge adm-badge-green font-mono">#{{ $o->daftra_invoice_id }}</span>
                                @endif
                            @else
                                <span class="text-muted text-xs">—</span>
                            @endif
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            <button wire:click="view({{ $o->id }})" class="adm-icon-btn" title="{{ __('messages.admin.view') }}" aria-label="{{ __('messages.admin.view') }}"><x-admin.icon name="eye" /></button>
                            @if (!$o->daftra_invoice_id && \App\Integrations\Daftra::isEnabled())
                                @can('orders.update')
<button wire:click="syncToDaftra({{ $o->id }})" wire:loading.attr="disabled"
                                    wire:target="syncToDaftra({{ $o->id }})"
                                    class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.sync_to_daftra') }}</button>
@endcan
                            @endif
                            @can('orders.delete')
<button wire:click="confirmDelete({{ $o->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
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
                    @include('livewire.admin.partials.notifications-tab', ['emailLogs' => $emailLogs, 'waLogs' => $waLogs, 'canResend' => auth('admin')->user()?->can('orders.update')])
                @else
                <div class="grid sm:grid-cols-2 gap-4 text-sm">
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.customer') }}</div>
                        <div class="font-bold">{{ $viewing->customer_name }} @if ($viewing->is_guest || !$viewing->customer_id) <span class="adm-badge adm-badge-amber">{{ __('messages.admin.guest') }}</span> @endif</div>
                        <div class="text-xs"><bdi dir="ltr">{{ $viewing->customer_phone }}</bdi></div>
                        <div class="text-xs text-muted">{{ $viewing->customer_email }}</div>
                    </div>
                    <div class="adm-well">
                        @if ($viewing->type === \App\Models\Order::TYPE_BASRA)
                            <div class="text-xs text-muted">{{ __('messages.admin.branch') }}</div>
                            <div class="font-bold">{{ optional($viewing->branch)->name ?? '—' }}</div>
                            <div class="text-xs text-muted">{{ optional($viewing->branch)->address }}</div>
                            <div class="text-xs"><bdi dir="ltr">{{ optional($viewing->branch)->phone }}</bdi></div>
                        @else
                            <div class="text-xs text-muted">{{ __('messages.admin.shipping') }}</div>
                            <div class="font-bold">{{ optional($viewing->governorate)->name ?? '—' }}</div>
                            <div class="text-xs text-muted">{{ $viewing->shipping_address }}</div>
                        @endif
                    </div>
                </div>

                @if ($viewing->notes)
                <div class="adm-well text-sm">
                    <div class="text-xs text-muted mb-1">{{ __('messages.admin.notes') }}</div>
                    <div class="text-ink">{{ $viewing->notes }}</div>
                </div>
                @endif

                @if ($viewing->cancellation_reason)
                <div class="bg-danger/10 border border-danger/30 rounded-lg p-3 text-sm">
                    <div class="text-xs text-danger mb-1">{{ __('messages.admin.cancellation_reason') }}</div>
                    <div class="text-ink">{{ $viewing->cancellation_reason }}</div>
                </div>
                @endif

                <div>
                    <h4 class="font-bold mb-2 text-ink">{{ __('messages.admin.items') }}</h4>
                    <div class="bg-subtle rounded-lg divide-y divide-line">
                        @foreach ($viewing->items as $it)
                            <div class="flex justify-between p-3 text-sm">
                                <div>
                                    <div class="font-bold">{{ $it->product_name ?: optional($it->product)->name }}</div>
                                    <div class="text-xs text-muted">{{ __('messages.admin.sku_label') }} {{ $it->product_sku }} · {{ __('messages.admin.qty_label') }} {{ $it->quantity }} × {{ number_format($it->unit_price) }} {{ __('messages.admin.currency') }}</div>
                                </div>
                                <div class="font-bold">{{ number_format($it->total) }} {{ __('messages.admin.currency') }}</div>
                            </div>
                        @endforeach
                    </div>
                </div>

                <div class="grid grid-cols-4 gap-3 text-sm">
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.subtotal') }}</div>{{ number_format($viewing->subtotal) }}
                    </div>
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.shipping') }}</div>{{ number_format($viewing->shipping_fee) }}
                    </div>
                    <div class="adm-well">
                        <div class="text-xs text-muted">{{ __('messages.admin.discount') }}</div><bdi dir="ltr">{{ $viewing->discount > 0 ? '-' : '' }}{{ number_format($viewing->discount) }}</bdi>
                    </div>
                    <div class="bg-gold/20 rounded-lg p-2">
                        <div class="text-xs text-gold-ink">{{ __('messages.admin.total') }}</div><span
                            class="font-bold">{{ number_format($viewing->total) }}</span>
                    </div>
                </div>

                <div class="adm-well flex flex-wrap items-center gap-3 text-sm">
                    <div class="flex-1 min-w-40">
                        <div class="text-xs text-muted">{{ __('messages.admin.payment_method') }}</div>
                        <span class="font-bold">{{ __('messages.admin.'.$viewing->payment_method) }}</span>
                    </div>
                    <span class="adm-badge {{ $viewing->payment_status === 'paid' ? 'adm-badge-green' : 'adm-badge-amber' }}">{{ __('messages.admin.'.$viewing->payment_status) }}</span>
                    @if ($viewing->payment_method === 'installment')
                        <a href="{{ route('admin.installments.index', ['q' => $viewing->reference]) }}" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.installment') }}</a>
                    @elseif ($viewing->payment_status === 'pending' && ! in_array($viewing->status, ['cancelled', 'refunded'], true))
                        @can('orders.update') <button type="button" wire:click="markPaid({{ $viewing->id }})" wire:confirm="{{ __('messages.admin.mark_paid_confirm') }}" class="adm-btn adm-btn-dark adm-btn-sm">{{ __('messages.admin.installments_page.mark_paid') }}</button> @endcan
                    @endif
                </div>

                @if ($viewing->type === \App\Models\Order::TYPE_DELIVERY)
                    <form wire:submit="saveTracking" class="border-t border-line pt-3">
                        <h4 class="font-bold text-ink">{{ __('messages.admin.tracking.title') }}</h4>
                        <p class="text-xs text-muted mb-2">{{ __('messages.admin.tracking.hint') }}</p>
                        <div class="flex flex-wrap items-end gap-3">
                            <div class="flex-1 min-w-40"><label class="adm-label" for="ship-co">{{ __('messages.admin.tracking.company') }}</label>
                                <input id="ship-co" wire:model="shippingCompany" maxlength="120" class="adm-input w-full"></div>
                            <div class="flex-1 min-w-40"><label class="adm-label" for="ship-no">{{ __('messages.admin.tracking.number') }}</label>
                                <input id="ship-no" dir="ltr" wire:model="trackingNumber" maxlength="120" class="adm-input w-full"></div>
                            @can('orders.update') <button class="adm-btn adm-btn-dark">{{ __('messages.admin.save') }}</button> @endcan
                        </div>
                        @error('trackingNumber') <p class="adm-error">{{ $message }}</p> @enderror
                    </form>
                @endif

                <div class="border-t border-line pt-3 flex items-center gap-3">
                    <a href="{{ $viewing->invoiceUrl() }}" target="_blank" rel="noopener" class="adm-btn adm-btn-ghost">{{ __('messages.admin.view_invoice') }}</a>
                </div>

                @if ($viewing->daftra_invoice_id)
                    <div class="border-t border-line pt-3 flex items-center gap-3">
                        <span class="text-xs text-muted">{{ __('messages.admin.daftra_invoice') }}</span>
                        @if ($viewing->daftra_invoice_url)
                            <a href="{{ $viewing->daftra_invoice_url }}" target="_blank"
                                class="adm-badge adm-badge-green font-mono hover:underline">#{{ $viewing->daftra_invoice_id }}</a>
                        @else
                            <span class="adm-badge adm-badge-green font-mono">#{{ $viewing->daftra_invoice_id }}</span>
                        @endif
                    </div>
                @endif

                <div class="border-t border-line pt-3">
                    <h4 class="font-bold text-ink mb-2">{{ __('messages.admin.change_status') }}</h4>
                    <div class="flex flex-wrap gap-2">
                        @foreach ($nextStatuses as $st)
                            @can('orders.change_status')
<button wire:click="changeStatus({{ $viewing->id }}, '{{ $st }}')"
                                @if ($st === \App\Models\Order::STATUS_REFUNDED) wire:confirm="{{ __('messages.admin.refund_confirm') }}" @endif
                                class="adm-chip {{ $viewing->status === $st ? 'is-on' : '' }}">
                                {{ __('notifications.order_statuses.'.$st) }}
                            </button>
@endcan
                        @endforeach
                    </div>
                </div>
                @endif
            </div>
        </div>
    @endif

    {{-- Cancellation Reason Modal --}}
    @if ($showCancelModal)
    <div class="adm-overlay z-50">
        <div class="adm-modal max-w-md">
            <h3 class="text-lg font-bold text-ink mb-1">{{ __('messages.admin.cancel_order') }}</h3>
            <p class="text-sm text-muted mb-4">{{ __('messages.admin.cancel_reason_required') }}</p>

            <textarea
                wire:model="cancellationReason"
                rows="3"
                placeholder="{{ __('messages.admin.cancel_reason_placeholder') }}"
                class="adm-input w-full"
            ></textarea>

            @error('cancellationReason')
                <p class="adm-error">{{ $message }}</p>
            @enderror

            <div class="flex justify-end gap-2 mt-4">
                <button wire:click="closeCancelModal" class="adm-btn adm-btn-ghost">
                    {{ __('messages.admin.cancel') }}
                </button>
                <button wire:click="confirmCancellation" class="adm-btn adm-btn-danger">
                    {{ __('messages.admin.confirm_cancellation') }}
                </button>
            </div>
        </div>
    </div>
    @endif
</div>