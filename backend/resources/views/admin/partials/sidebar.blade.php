{{-- fixed on large screens, a drawer below them (topbar menu button sets `nav`) --}}
<div x-show="nav" x-cloak x-transition.opacity.duration.150ms @click="nav = false" class="fixed inset-0 z-30 bg-black/60 lg:hidden"></div>
<aside id="admin-nav" :class="nav ? 'max-lg:translate-x-0 max-lg:visible' : 'max-lg:invisible ltr:max-lg:-translate-x-full rtl:max-lg:translate-x-full'"
    class="fixed inset-y-0 start-0 z-40 flex w-66 max-w-[86vw] flex-col bg-nav text-nav-text transition-[transform,visibility] duration-200 max-lg:invisible ltr:max-lg:-translate-x-full rtl:max-lg:translate-x-full">
    <a href="{{ route('admin.dashboard') }}" class="m-4 mb-2 flex items-center justify-center rounded-xl bg-white px-4 py-2.5">
        <img src="{{ asset('images/admin/logo.webp') }}" alt="Tire Max Iraq" width="132" height="52">
    </a>
    <nav class="nice-scroll flex-1 space-y-1 overflow-y-auto px-3 py-3" aria-label="{{ __('messages.admin.dashboard') }}">
        @can('dashboard.view')
            <a href="{{ route('admin.dashboard') }}" class="adm-nav-link" @if (request()->routeIs('admin.dashboard')) aria-current="page" @endif>
                <x-admin.icon name="dashboard" :size="20" /> {{ __('messages.admin.dashboard') }}
            </a>
        @endcan
        @foreach (\App\Support\AdminNav::sections() as $section)
            {{-- open state comes only from the current page (no remembered state) --}}
            <div x-data="{ open: @js($section['active']) }">
                <button type="button" @click="open = !open" :aria-expanded="open.toString()" aria-controls="nav-{{ $section['key'] }}" class="adm-nav-link {{ $section['active'] ? '!text-white' : '' }}">
                    <x-admin.icon :name="$section['icon']" :size="20" />
                    <span class="flex-1">{{ $section['label'] }}</span>
                    @if ($count = $section['items']->sum('badge'))<span x-show="!open" class="adm-count">{{ $count }}</span>@endif
                    <x-admin.icon name="chevron" :size="16" class="transition-transform duration-200" x-bind:class="open && 'rotate-180'" />
                </button>
                <div id="nav-{{ $section['key'] }}" x-show="open" x-collapse @if (! $section['active']) x-cloak @endif class="ms-5.5 border-s border-white/15 ps-2.5">
                    <div class="space-y-0.5 py-1">
                        @foreach ($section['items'] as $item)
                            <a href="{{ $item['url'] }}" class="adm-nav-link" @if ($item['active']) aria-current="page" @endif>
                                <x-admin.icon :name="$item['icon']" :size="17" />
                                <span class="flex-1">{{ $item['label'] }}</span>
                                @if ($item['badge'])<span class="adm-count">{{ $item['badge'] }}</span>@endif
                            </a>
                        @endforeach
                    </div>
                </div>
            </div>
        @endforeach
    </nav>
</aside>
