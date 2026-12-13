<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-xl font-bold">{{ __('messages.admin.orders') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="statusFilter" :options="collect($statuses)->map(fn($st) => ['value' => $st, 'label' => __('notifications.order_statuses.'.$st)])->all()" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-40" />
                <x-admin.select wire:model.live="typeFilter" :options="[['value' => 'basra', 'label' => __('messages.admin.basra')], ['value' => 'delivery', 'label' => __('messages.admin.delivery')]]" :searchable="false" placeholder="{{ __('messages.admin.all_types') }}" class="w-36" />
                <x-admin.select wire:model.live="paymentMethod" :options="[['value' => 'cod', 'label' => __('messages.admin.cod')], ['value' => 'bank_transfer', 'label' => __('messages.admin.bank_transfer')], ['value' => 'paymob', 'label' => 'paymob']]" :searchable="false" placeholder="{{ __('messages.admin.payment_method') }}" class="w-44" />
                <x-admin.select wire:model.live="paymentStatus" :options="[['value' => 'pending', 'label' => __('messages.admin.pending')], ['value' => 'paid', 'label' => __('messages.admin.paid')], ['value' => 'failed', 'label' => __('messages.admin.failed')], ['value' => 'refunded', 'label' => __('messages.admin.refunded')]]" :searchable="false" placeholder="{{ __('messages.admin.payment_status') }}" class="w-40" />
                <x-admin.select wire:model.live="branchFilter" :options="$branches->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_branches') }}" class="w-44" />
                <x-admin.select wire:model.live="governorateFilter" :options="$governorates->map(fn($x) => ['value' => $x->id, 'label' => $x->name])->all()" :searchable="true" placeholder="{{ __('messages.admin.all_governorates') }}" class="w-44" />
                <x-admin.select wire:model.live="customerKind" :options="[['value' => 'registered', 'label' => __('messages.admin.registered')], ['value' => 'guest', 'label' => __('messages.admin.guest')]]" :searchable="false" placeholder="{{ __('messages.admin.all_customers') }}" class="w-40" />
                <x-admin.date-range />
                <input type="number" wire:model.live.debounce.500ms="totalMin" placeholder="{{ __('messages.admin.min_total') }}" class="w-28 bg-stone-800 border border-stone-700 rounded-lg px-2 py-2 text-sm"><input type="number" wire:model.live.debounce.500ms="totalMax" placeholder="{{ __('messages.admin.max_total') }}" class="w-28 bg-stone-800 border border-stone-700 rounded-lg px-2 py-2 text-sm">
            </x-admin.filter-bar>
            
        </div>
    </div>
    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60">
                <tr>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.ref') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.customer') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.type') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.total') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.status') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.date') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.daftra') }}</th>
                    <th class="px-4 py-3 text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($items as $o)
                    <tr class="hover:bg-stone-800/40">
                        <td class="px-4 py-3 font-mono text-yellow-500">{{ $o->reference }}</td>
                        <td class="px-4 py-3">{{ $o->customer_name }} @if ($o->is_guest || !$o->customer_id) <span class="px-1.5 py-0.5 rounded bg-amber-500/20 text-amber-400 text-[10px] align-middle">{{ __('messages.admin.guest') }}</span> @endif
                            <div class="text-xs text-stone-400">{{ $o->customer_phone }}</div>
                        </td>
                        <td class="px-4 py-3 text-stone-400">{{ __('messages.admin.'.$o->type) }}</td>
                        <td class="px-4 py-3 font-bold">{{ number_format($o->total) }} {{ __('messages.admin.currency') }}</td>
                        <td class="px-4 py-3"><span
                                class="px-2 py-0.5 bg-stone-800 rounded-full text-xs">{{ __('notifications.order_statuses.'.$o->status) }}</span></td>
                        <td class="px-4 py-3 text-stone-400 text-xs">{{ $o->created_at->format('Y-m-d H:i') }}</td>
                        <td class="px-4 py-3">
                            @if ($o->daftra_invoice_id)
                                @if ($o->daftra_invoice_url)
                                    <a href="{{ $o->daftra_invoice_url }}" target="_blank"
                                        class="px-2 py-0.5 rounded-full text-xs bg-emerald-500/20 text-emerald-400 font-mono hover:underline">#{{ $o->daftra_invoice_id }}</a>
                                @else
                                    <span class="px-2 py-0.5 rounded-full text-xs bg-emerald-500/20 text-emerald-400 font-mono">#{{ $o->daftra_invoice_id }}</span>
                                @endif
                            @else
                                <span class="text-stone-600 text-xs">—</span>
                            @endif
                        </td>
                        <td class="px-4 py-3 text-end">
                            <button wire:click="view({{ $o->id }})" class="text-yellow-500 text-xs me-3">{{ __('messages.admin.view') }}</button>
                            @if (!$o->daftra_invoice_id && \App\Integrations\Daftra::isEnabled())
                                @can('orders.update')
<button wire:click="syncToDaftra({{ $o->id }})" wire:loading.attr="disabled"
                                    wire:target="syncToDaftra({{ $o->id }})"
                                    class="bg-blue-500 text-white text-xs px-2 py-1 rounded-md me-3 disabled:opacity-50">{{ __('messages.admin.sync_to_daftra') }}</button>
@endcan
                            @endif
                            @can('orders.delete')
<button wire:click="confirmDelete({{ $o->id }})"
                                class="text-red-400 text-xs">{{ __('messages.admin.delete') }}</button>
@endcan
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="8" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td>
                    </tr>
                @endforelse
            </tbody>
        </table>
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    @if ($viewing)
        <div class="fixed inset-0 bg-black/60 flex items-center justify-center z-40 p-4" wire:click.self="close">
            <div
                class="bg-stone-900 border border-stone-800 rounded-2xl w-full max-w-3xl p-6 space-y-4 max-h-[90vh] overflow-y-auto">
                <div class="flex justify-between items-start">
                    <div>
                        <h3 class="text-lg font-bold text-yellow-500">{{ $viewing->reference }}</h3>
                        <p class="text-xs text-stone-400">{{ $viewing->created_at->format('Y-m-d H:i') }}</p>
                    </div>
                    <button wire:click="close" class="text-stone-400 hover:text-stone-100">✕</button>
                </div>


                <div class="flex gap-2 border-b border-stone-800 pb-2 text-sm">
                    <button wire:click="$set('tab','details')" class="px-3 py-1 rounded-full {{ $tab === 'details' ? 'bg-yellow-500 text-stone-950 font-bold' : 'bg-stone-800' }}">{{ __('messages.admin.details') }}</button>
                    <button wire:click="$set('tab','notifications')" class="px-3 py-1 rounded-full {{ $tab === 'notifications' ? 'bg-yellow-500 text-stone-950 font-bold' : 'bg-stone-800' }}">{{ __('messages.admin.notifications') }}</button>
                </div>
                @if ($tab === 'notifications')
                    @include('livewire.admin.partials.notifications-tab', ['emailLogs' => $emailLogs, 'waLogs' => $waLogs, 'canResend' => auth('admin')->user()?->can('orders.update')])
                @else
                <div class="grid sm:grid-cols-2 gap-4 text-sm">
                    <div class="bg-stone-800/50 rounded-lg p-3">
                        <div class="text-xs text-stone-400">{{ __('messages.admin.customer') }}</div>
                        <div class="font-bold">{{ $viewing->customer_name }} @if ($viewing->is_guest || !$viewing->customer_id) <span class="px-1.5 py-0.5 rounded bg-amber-500/20 text-amber-400 text-[10px] align-middle">{{ __('messages.admin.guest') }}</span> @endif</div>
                        <div class="text-xs">{{ $viewing->customer_phone }}</div>
                        <div class="text-xs text-stone-400">{{ $viewing->customer_email }}</div>
                    </div>
                    <div class="bg-stone-800/50 rounded-lg p-3">
                        @if ($viewing->type === \App\Models\Order::TYPE_BASRA)
                            <div class="text-xs text-stone-400">{{ __('messages.admin.branch') }}</div>
                            <div class="font-bold">{{ optional($viewing->branch)->name ?? '—' }}</div>
                            <div class="text-xs text-stone-400">{{ optional($viewing->branch)->address }}</div>
                            <div class="text-xs">{{ optional($viewing->branch)->phone }}</div>
                        @else
                            <div class="text-xs text-stone-400">{{ __('messages.admin.shipping') }}</div>
                            <div class="font-bold">{{ optional($viewing->governorate)->name ?? '—' }}</div>
                            <div class="text-xs text-stone-400">{{ $viewing->shipping_address }}</div>
                        @endif
                    </div>
                </div>

                @if ($viewing->notes)
                <div class="bg-stone-800/50 rounded-lg p-3 text-sm">
                    <div class="text-xs text-stone-400 mb-1">{{ __('messages.admin.notes') }}</div>
                    <div class="text-stone-200">{{ $viewing->notes }}</div>
                </div>
                @endif

                @if ($viewing->cancellation_reason)
                <div class="bg-red-500/10 border border-red-500/30 rounded-lg p-3 text-sm">
                    <div class="text-xs text-red-400 mb-1">{{ __('messages.admin.cancellation_reason') }}</div>
                    <div class="text-stone-200">{{ $viewing->cancellation_reason }}</div>
                </div>
                @endif

                <div>
                    <h4 class="font-bold mb-2 text-stone-200">{{ __('messages.admin.items') }}</h4>
                    <div class="bg-stone-800/30 rounded-lg divide-y divide-stone-800">
                        @foreach ($viewing->items as $it)
                            <div class="flex justify-between p-3 text-sm">
                                <div>
                                    <div class="font-bold">{{ $it->product_name ?: optional($it->product)->name }}</div>
                                    <div class="text-xs text-stone-400">{{ __('messages.admin.sku_label') }} {{ $it->product_sku }} · {{ __('messages.admin.qty_label') }} {{ $it->quantity }} × {{ number_format($it->unit_price) }} {{ __('messages.admin.currency') }}</div>
                                </div>
                                <div class="font-bold">{{ number_format($it->total) }} {{ __('messages.admin.currency') }}</div>
                            </div>
                        @endforeach
                    </div>
                </div>

                <div class="grid grid-cols-4 gap-3 text-sm">
                    <div class="bg-stone-800/50 rounded-lg p-2">
                        <div class="text-xs text-stone-400">{{ __('messages.admin.subtotal') }}</div>{{ number_format($viewing->subtotal) }}
                    </div>
                    <div class="bg-stone-800/50 rounded-lg p-2">
                        <div class="text-xs text-stone-400">{{ __('messages.admin.shipping') }}</div>{{ number_format($viewing->shipping_fee) }}
                    </div>
                    <div class="bg-stone-800/50 rounded-lg p-2">
                        <div class="text-xs text-stone-400">{{ __('messages.admin.discount') }}</div>-{{ number_format($viewing->discount) }}
                    </div>
                    <div class="bg-yellow-500/20 rounded-lg p-2">
                        <div class="text-xs text-yellow-500">{{ __('messages.admin.total') }}</div><span
                            class="font-bold">{{ number_format($viewing->total) }}</span>
                    </div>
                </div>

                @if ($viewing->daftra_invoice_id)
                    <div class="border-t border-stone-800 pt-3 flex items-center gap-3">
                        <span class="text-xs text-stone-400">{{ __('messages.admin.daftra_invoice') }}</span>
                        @if ($viewing->daftra_invoice_url)
                            <a href="{{ $viewing->daftra_invoice_url }}" target="_blank"
                                class="px-2 py-0.5 rounded-full text-xs bg-emerald-500/20 text-emerald-400 font-mono hover:underline">#{{ $viewing->daftra_invoice_id }}</a>
                        @else
                            <span class="px-2 py-0.5 rounded-full text-xs bg-emerald-500/20 text-emerald-400 font-mono">#{{ $viewing->daftra_invoice_id }}</span>
                        @endif
                    </div>
                @endif

                <div class="border-t border-stone-800 pt-3">
                    <h4 class="font-bold text-stone-200 mb-2">{{ __('messages.admin.change_status') }}</h4>
                    <div class="flex flex-wrap gap-2">
                        @foreach ($statuses as $st)
                            @can('orders.change_status')
<button wire:click="changeStatus({{ $viewing->id }}, '{{ $st }}')"
                                class="px-3 py-1 rounded-full text-xs {{ $viewing->status === $st ? 'bg-yellow-500 text-stone-950 font-bold' : 'bg-stone-800 hover:bg-stone-700' }}">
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
    <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/70">
        <div class="bg-stone-900 border border-stone-700 rounded-xl p-6 w-full max-w-md shadow-2xl">
            <h3 class="text-lg font-bold text-stone-100 mb-1">{{ __('messages.admin.cancel_order') }}</h3>
            <p class="text-sm text-stone-400 mb-4">{{ __('messages.admin.cancel_reason_required') }}</p>

            <textarea
                wire:model="cancellationReason"
                rows="3"
                placeholder="{{ __('messages.admin.cancel_reason_placeholder') }}"
                class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm text-stone-100 placeholder-stone-500 focus:outline-none focus:border-yellow-500 resize-none"
            ></textarea>

            @error('cancellationReason')
                <p class="text-red-400 text-xs mt-1">{{ $message }}</p>
            @enderror

            <div class="flex justify-end gap-2 mt-4">
                <button wire:click="closeCancelModal" class="px-4 py-2 rounded-lg text-sm bg-stone-800 hover:bg-stone-700 text-stone-300">
                    {{ __('messages.admin.cancel') }}
                </button>
                <button wire:click="confirmCancellation" class="px-4 py-2 rounded-lg text-sm bg-red-600 hover:bg-red-700 text-white font-bold">
                    {{ __('messages.admin.confirm_cancellation') }}
                </button>
            </div>
        </div>
    </div>
    @endif
</div>