@php
    $section = \App\Support\AdminNav::sections()->firstWhere('active', true);
    $page = $section ? $section['items']->firstWhere('active', true) : null;
    $other = app()->getLocale() === 'ar' ? 'en' : 'ar';
    $me = auth('admin')->user();
@endphp
<header class="sticky top-0 z-20 flex h-16 items-center justify-between gap-3 border-b border-line bg-surface px-3 sm:px-6">
    <div class="flex min-w-0 items-center gap-2">
        <button type="button" class="adm-icon-btn lg:hidden" @click="nav = true" :aria-expanded="nav.toString()" aria-controls="admin-nav" aria-label="{{ __('messages.admin.ui.menu') }}"><x-admin.icon name="menu" :size="22" /></button>
        <div class="flex min-w-0 items-center gap-1.5 text-sm">
            @if ($page)
                <span class="hidden text-muted sm:inline">{{ $section['label'] }}</span>
                <x-admin.icon name="next" :size="15" class="hidden text-muted sm:inline rtl:rotate-180" />
            @endif
            <span class="truncate font-semibold">{{ $page['label'] ?? __('messages.admin.dashboard') }}</span>
        </div>
    </div>

    <div class="flex items-center gap-1">
        <livewire:admin.alert-bell />
        <button type="button" class="adm-icon-btn" aria-label="{{ __('messages.admin.ui.theme') }}" title="{{ __('messages.admin.ui.theme') }}" x-data
            @click="const t = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'; document.documentElement.dataset.theme = t; localStorage.setItem('admin-theme', t)">
            <x-admin.icon name="moon" :size="20" class="in-data-[theme=dark]:hidden" /><x-admin.icon name="sun" :size="20" class="hidden in-data-[theme=dark]:block" />
        </button>
        <form method="POST" action="{{ route('admin.locale.switch', $other) }}">
            @csrf
            <button class="adm-icon-btn !w-auto gap-1.5 px-2.5 text-sm font-semibold" lang="{{ $other }}"><x-admin.icon name="languages" :size="20" /><span class="hidden sm:inline">{{ $other === 'ar' ? 'العربية' : 'English' }}</span></button>
        </form>
        <div class="relative ms-1" x-data="{ open: false }" @keydown.escape="open = false" @click.outside="open = false">
            <button type="button" @click="open = !open" :aria-expanded="open.toString()" aria-label="{{ $me->name }}" class="flex items-center gap-2 rounded-xl p-1 hover:bg-subtle sm:pe-2">
                <span class="flex h-8 w-8 items-center justify-center rounded-full bg-gold text-sm font-bold text-nav">{{ mb_strtoupper(mb_substr($me->name ?? 'A', 0, 1)) }}</span>
                <span class="hidden max-w-40 truncate text-sm font-semibold sm:inline">{{ $me->name }}</span>
                <x-admin.icon name="chevron" :size="16" class="hidden text-muted sm:inline" />
            </button>
            <div x-show="open" x-cloak x-transition.opacity.duration.120ms class="adm-pop end-0 w-56">
                <div class="border-b border-line px-3.5 py-3"><p class="truncate text-sm font-semibold">{{ $me->name }}</p><p class="truncate text-xs text-muted" dir="ltr">{{ $me->email }}</p></div>
                <form method="POST" action="{{ route('admin.logout') }}">@csrf
                    <button class="adm-menu-item text-danger"><x-admin.icon name="logout" /> {{ __('messages.admin.logout') }}</button></form>
            </div>
        </div>
    </div>
</header>
