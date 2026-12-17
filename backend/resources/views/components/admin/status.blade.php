{{-- order / booking / payment state: one colour meaning everywhere, always with its name --}}
@props(['value', 'label'])
@php
    $tone = match ($value) {
        'completed', 'delivered', 'paid', 'sent', 'approved', 'success' => 'adm-badge-green',
        'pending', 'queued', 'no_show' => 'adm-badge-amber',
        'confirmed', 'processing', 'shipped', 'in_progress' => 'adm-badge-blue',
        'cancelled', 'failed', 'refunded', 'rejected', 'error' => 'adm-badge-red',
        default => '',
    };
@endphp
<span {{ $attributes->class(['adm-badge', $tone]) }}>{{ $label }}</span>
