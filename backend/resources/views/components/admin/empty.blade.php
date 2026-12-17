@props(['title' => null, 'hint' => null, 'icon' => 'inbox'])
<div {{ $attributes->class('adm-empty') }}>
    <span class="adm-empty-icon"><x-admin.icon :name="$icon" :size="26" /></span>
    <p class="font-bold">{{ $title ?? __('messages.admin.no_data') }}</p>
    @if ($hint)<p class="text-sm text-muted">{{ $hint }}</p>@endif
    {{ $slot }}
</div>
