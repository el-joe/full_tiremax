{{-- Printable invoice opened from the signed WhatsApp link; "Save as PDF" comes from the browser's print dialog. --}}
@php $rtl = app()->getLocale() === 'ar'; $money = fn ($v) => number_format((float) $v) . ' ' . __('messages.admin.currency'); @endphp
<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}" dir="{{ $rtl ? 'rtl' : 'ltr' }}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="robots" content="noindex">
    <title>{{ __('messages.invoice.title') }} {{ $order->reference }}</title>
    <style>
        @page { size: A4; margin: 14mm }
        * { box-sizing: border-box }
        body { font: 14px/1.6 'Almarai', 'Segoe UI', Tahoma, sans-serif; color: #1c1917; background: #f5f5f4; margin: 0 }
        main { max-width: 820px; margin: 24px auto; background: #fff; padding: 32px; border-radius: 12px }
        header { display: flex; justify-content: space-between; gap: 16px; border-bottom: 4px solid #fdb604; padding-bottom: 16px }
        h1 { margin: 0; font-size: 24px } h2 { margin: 0; font-size: 20px }
        .muted { color: #57534e; font-size: 13px }
        .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin: 20px 0 }
        table { width: 100%; border-collapse: collapse } th { background: #f5f5f4 }
        th, td { padding: 10px; text-align: start; border-bottom: 1px solid #e7e5e4 }
        td.n, th.n { text-align: end; white-space: nowrap }
        .total td { font-weight: 800; font-size: 17px; border-bottom: 0 }
        button { background: #1c1917; color: #fff; border: 0; border-radius: 8px; padding: 10px 20px; font: inherit; font-weight: 700; cursor: pointer }
        @media (max-width: 560px) { main { margin: 0; border-radius: 0; padding: 18px } .grid { grid-template-columns: 1fr } }
        @media print { body { background: #fff } main { margin: 0; padding: 0; max-width: none } .no-print { display: none } }
    </style>
</head>
<body>
<main>
    <header>
        <div><h1>{{ $store }}</h1><div class="muted" dir="ltr" style="text-align: {{ $rtl ? 'right' : 'left' }}">{{ $phone }}</div></div>
        <div><h2>{{ __('messages.invoice.title') }}</h2><div dir="ltr">{{ $order->reference }}</div>
            <div class="muted">{{ ($order->placed_at ?? $order->created_at)->format('Y-m-d') }}</div></div>
    </header>
    <div class="grid">
        <div><div class="muted">{{ __('messages.admin.customer') }}</div><strong>{{ $order->customer_name }}</strong><div dir="ltr" style="text-align: {{ $rtl ? 'right' : 'left' }}">{{ $order->customer_phone }}</div></div>
        <div><div class="muted">{{ $order->type === 'basra' ? __('messages.admin.branch') : __('messages.admin.shipping') }}</div>
            <strong>{{ $order->type === 'basra' ? $order->branch?->name : $order->governorate?->name }}</strong><div>{{ $order->shipping_address }}</div></div>
    </div>
    <table>
        <thead><tr><th>{{ __('messages.admin.product') }}</th><th class="n">{{ __('messages.invoice.qty') }}</th><th class="n">{{ __('messages.admin.price') }}</th><th class="n">{{ __('messages.admin.total') }}</th></tr></thead>
        <tbody>
        @foreach ($order->items as $i)
            <tr><td>{{ $i->product_name }}</td><td class="n">{{ $i->quantity }}</td><td class="n">{{ $money($i->unit_price) }}</td><td class="n">{{ $money($i->total) }}</td></tr>
        @endforeach
        <tr><td colspan="3" class="n">{{ __('messages.admin.subtotal') }}</td><td class="n">{{ $money($order->subtotal) }}</td></tr>
        @if ($order->discount > 0)<tr><td colspan="3" class="n">{{ __('messages.admin.discount') }}</td><td class="n">-{{ $money($order->discount) }}</td></tr>@endif
        @if ($order->shipping_fee > 0)<tr><td colspan="3" class="n">{{ __('messages.admin.shipping') }}</td><td class="n">{{ $money($order->shipping_fee) }}</td></tr>@endif
        <tr class="total"><td colspan="3" class="n">{{ __('messages.admin.total') }}</td><td class="n">{{ $money($order->total) }}</td></tr>
        </tbody>
    </table>
    <p class="muted">{{ __('messages.invoice.payment') }}: {{ __('messages.admin.' . $order->payment_method) }} — {{ __('messages.invoice.thanks') }}</p>
    <p class="no-print"><button type="button" onclick="print()">{{ __('messages.invoice.print') }}</button></p>
</main>
</body>
</html>
