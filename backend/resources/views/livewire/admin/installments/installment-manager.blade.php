@php
    $badge = [
        'late' => [__('messages.admin.installments_page.late'), 'bg-red-500/20 text-red-400'],
        'due_soon' => [__('messages.admin.installments_page.due_soon'), 'bg-amber-500/20 text-amber-400'],
        'pending' => [__('messages.admin.installments_page.pending'), 'bg-stone-700 text-stone-300'],
        'paid' => [__('messages.admin.installments_page.paid'), 'bg-emerald-500/20 text-emerald-400'],
    ];
    $tabs = ['all' => __('messages.admin.installments_page.all'), 'late' => __('messages.admin.installments_page.late'), 'due_soon' => __('messages.admin.installments_page.due_week'), 'verify' => __('messages.admin.installments_page.verify'), 'pending' => __('messages.admin.installments_page.pending'), 'paid' => __('messages.admin.installments_page.paid')];
@endphp
<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-xl font-bold">{{ __('messages.admin.installments_page.title') }}</h2>
        <div class="flex gap-2">
            <input type="search" wire:model.live.debounce.400ms="search" placeholder="{{ __('messages.admin.installments_page.search') }}"
                class="bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm w-64">
            <a href="{{ route('admin.settings.index') }}" class="px-3 py-2 rounded-lg bg-stone-800 text-sm">{{ __('messages.admin.installments_page.configure') }}</a>
        </div>
    </div>

    <div class="grid grid-cols-2 lg:grid-cols-4 gap-3">
        @foreach ([['late', __('messages.admin.installments_page.late'), 'text-red-400'], ['due_soon', __('messages.admin.installments_page.due_week'), 'text-amber-400'], ['verify', __('messages.admin.installments_page.verify'), 'text-yellow-500'], ['paid', __('messages.admin.installments_page.paid'), 'text-emerald-400']] as [$k, $l, $c])
            <button type="button" wire:click="$set('tab', '{{ $k }}')" class="text-start bg-stone-900 border border-stone-800 rounded-2xl p-4">
                <div class="text-xs text-stone-400">{{ $l }}</div>
                <div class="text-lg font-bold {{ $c }}">{{ $stats[$k]['count'] }} · {{ number_format($stats[$k]['amount']) }} {{ __('messages.admin.installments_page.currency') }}</div>
            </button>
        @endforeach
    </div>

    <div class="flex gap-2 flex-wrap">
        @foreach ($tabs as $k => $l)
            <button type="button" wire:click="$set('tab', '{{ $k }}')"
                class="px-4 py-1.5 rounded-full text-sm font-bold {{ $tab === $k ? 'bg-yellow-500 text-stone-950' : 'bg-stone-800' }}">{{ $l }}</button>
        @endforeach
    </div>

    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60">
                <tr>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.installments_page.order') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.installments_page.customer') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.installments_page.number') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.installments_page.amount') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.installments_page.due_date') }}</th>
                    <th class="px-4 py-3 text-start">{{ __('messages.admin.installments_page.status') }}</th>
                    <th class="px-4 py-3 text-end">{{ __('messages.admin.installments_page.actions') }}</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($items as $i)
                    @php($ds = $i->display_status)
                    <tr class="hover:bg-stone-800/40" wire:key="inst-{{ $i->id }}">
                        <td class="px-4 py-3 font-mono"><a class="text-yellow-500" href="{{ route('admin.orders.index', ['q' => $i->order->reference]) }}">{{ $i->order->reference }}</a></td>
                        <td class="px-4 py-3">{{ $i->order->customer_name }}<div class="text-xs text-stone-400">{{ $i->order->customer_phone }}</div></td>
                        <td class="px-4 py-3">{{ $i->sequence === 0 ? __('messages.admin.installments_page.down_payment') : $i->sequence . '/' . $i->order->installment_months }}</td>
                        <td class="px-4 py-3 font-bold">{{ number_format($i->amount) }} {{ __('messages.admin.installments_page.currency') }}</td>
                        <td class="px-4 py-3 text-stone-400">{{ $i->due_date->format('Y-m-d') }}
                            @if ($ds === 'late')<div class="text-xs text-red-400">{{ __('messages.admin.installments_page.overdue', ['n' => $i->due_date->diffInDays(now()->startOfDay())]) }}</div>@endif</td>
                        <td class="px-4 py-3"><span class="px-2 py-0.5 rounded-full text-xs {{ $badge[$ds][1] }}">{{ $badge[$ds][0] }}</span>
                            @if ($i->paid_at)<div class="text-[10px] text-stone-500">{{ $i->paid_at->format('Y-m-d') }}</div>@endif</td>
                        <td class="px-4 py-3 text-end space-x-2 rtl:space-x-reverse">
                            @if ($i->sequence === 0 && $i->order->payment_proof)
                                <a href="{{ asset('storage/' . $i->order->payment_proof) }}" target="_blank" class="text-stone-300 underline text-xs">{{ __('messages.admin.installments_page.view_proof') }}</a>
                            @endif
                            @can('orders.update')
                                @if ($i->status === 'paid')
                                    <button type="button" wire:click="setPaid({{ $i->id }}, false)" class="text-xs text-stone-400 underline">{{ __('messages.admin.installments_page.undo') }}</button>
                                @else
                                    <button type="button" wire:click="setPaid({{ $i->id }})" class="px-3 py-1 rounded-lg bg-yellow-500 text-stone-950 text-xs font-bold">{{ __('messages.admin.installments_page.mark_paid') }}</button>
                                @endif
                            @endcan
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="7" class="px-4 py-10 text-center text-stone-500">{{ __('messages.admin.installments_page.empty') }}</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    {{ $items->links() }}
</div>
