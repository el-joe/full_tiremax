@props(['from' => 'from', 'to' => 'to'])
{{-- dir=ltr: in an RTL page Chrome renders the native date mask reversed ("قنس/رهش/موي") --}}
<div {{ $attributes->merge(['class' => 'flex items-center gap-1']) }}>
    <input type="date" dir="ltr" lang="en-GB" wire:model.live="{{ $from }}" title="{{ __('messages.admin.from') }}" aria-label="{{ __('messages.admin.from') }}"
        class="adm-input">
    <span class="text-muted text-xs">&ndash;</span>
    <input type="date" dir="ltr" lang="en-GB" wire:model.live="{{ $to }}" title="{{ __('messages.admin.to') }}" aria-label="{{ __('messages.admin.to') }}"
        class="adm-input">
</div>
