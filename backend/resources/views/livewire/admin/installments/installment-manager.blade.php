@php
    $badge = [
        'late' => [__('messages.admin.installments_page.late'), 'adm-badge-red'],
        'due_soon' => [__('messages.admin.installments_page.due_soon'), 'adm-badge-amber'],
        'pending' => [__('messages.admin.installments_page.pending'), 'adm-badge-gray'],
        'paid' => [__('messages.admin.installments_page.paid'), 'adm-badge-green'],
    ];
    $tabs = ['all' => __('messages.admin.installments_page.all'), 'late' => __('messages.admin.installments_page.late'), 'due_soon' => __('messages.admin.installments_page.due_week'), 'verify' => __('messages.admin.installments_page.verify'), 'pending' => __('messages.admin.installments_page.pending'), 'paid' => __('messages.admin.installments_page.paid')];
@endphp
<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.installments_page.title') }}</h2>
        <div class="flex gap-2">
            <input type="search" wire:model.live.debounce.400ms="search" placeholder="{{ __('messages.admin.installments_page.search') }}"
                class="adm-input w-64">
            <a href="{{ route('admin.settings.index') }}" class="adm-btn adm-btn-ghost">{{ __('messages.admin.installments_page.configure') }}</a>
        </div>
    </div>

    <div class="grid grid-cols-2 lg:grid-cols-4 gap-3">
        @foreach ([['late', __('messages.admin.installments_page.late'), 'text-danger'], ['due_soon', __('messages.admin.installments_page.due_week'), 'text-warning'], ['verify', __('messages.admin.installments_page.verify'), 'text-gold-ink'], ['paid', __('messages.admin.installments_page.paid'), 'text-success']] as [$k, $l, $c])
            <button type="button" wire:click="$set('tab', '{{ $k }}')" class="adm-card p-4 text-start hover:border-muted {{ $tab === $k ? '!border-gold' : '' }}">
                <div class="text-xs text-muted">{{ $l }}</div>
                <div class="text-lg font-bold {{ $c }}">{{ $stats[$k]['count'] }} · {{ number_format($stats[$k]['amount']) }} {{ __('messages.admin.installments_page.currency') }}</div>
            </button>
        @endforeach
    </div>

    <div class="flex gap-2 flex-wrap">
        @foreach ($tabs as $k => $l)
            <button type="button" wire:click="$set('tab', '{{ $k }}')"
                class="adm-chip {{ $tab === $k ? 'is-on' : '' }}">{{ $l }}</button>
        @endforeach
    </div>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.installments_page.order') }}</th>
                    <th>{{ __('messages.admin.installments_page.customer') }}</th>
                    <th>{{ __('messages.admin.installments_page.number') }}</th>
                    <th>{{ __('messages.admin.installments_page.amount') }}</th>
                    <th>{{ __('messages.admin.installments_page.due_date') }}</th>
                    <th>{{ __('messages.admin.installments_page.status') }}</th>
                    <th class="text-end">{{ __('messages.admin.installments_page.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $i)
                    @php($ds = $i->display_status)
                    <tr wire:key="inst-{{ $i->id }}">
                        <td class="font-mono"><a class="text-gold-ink" href="{{ route('admin.orders.index', ['q' => $i->order->reference]) }}">{{ $i->order->reference }}</a></td>
                        <td>{{ $i->order->customer_name }}<div class="text-xs text-muted"><bdi dir="ltr">{{ $i->order->customer_phone }}</bdi></div></td>
                        <td>{{ $i->sequence === 0 ? __('messages.admin.installments_page.down_payment') : $i->sequence . '/' . $i->order->installment_months }}</td>
                        <td class="font-bold">{{ number_format($i->amount) }} {{ __('messages.admin.installments_page.currency') }}</td>
                        <td class="text-muted"><bdi dir="ltr">{{ $i->due_date->format('Y-m-d') }}</bdi>
                            @if ($ds === 'late')<div class="adm-error">{{ __('messages.admin.installments_page.overdue', ['n' => $i->due_date->diffInDays(now()->startOfDay())]) }}</div>@endif</td>
                        <td><span class="adm-badge {{ $badge[$ds][1] }}">{{ $badge[$ds][0] }}</span>
                            @if ($i->paid_at)<div class="text-xs text-muted"><bdi dir="ltr">{{ $i->paid_at->format('Y-m-d') }}</bdi></div>@endif</td>
                        <td class="text-end space-x-2 rtl:space-x-reverse"><div class="adm-actions">
                            @if ($i->sequence === 0 && $i->order->payment_proof)
                                <a href="{{ asset('storage/' . $i->order->payment_proof) }}" target="_blank" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.installments_page.view_proof') }}</a>
                            @endif
                            @can('orders.update')
                                @if ($i->status === 'paid')
                                    <button type="button" wire:click="setPaid({{ $i->id }}, false)" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.installments_page.undo') }}</button>
                                @else
                                    <button type="button" wire:click="setPaid({{ $i->id }})" class="adm-btn adm-btn-primary adm-btn-sm">{{ __('messages.admin.installments_page.mark_paid') }}</button>
                                @endif
                            @endcan
                        </div></td>
                    </tr>
                @empty
                    <tr><td colspan="7" class="py-10 text-center text-muted">{{ __('messages.admin.installments_page.empty') }}</td></tr>
                @endforelse
            </tbody>
        </table></div>
    </div>
    {{ $items->links() }}
</div>
