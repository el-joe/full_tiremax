@php
    $nav = [
        ['can' => 'dashboard.view', 'route' => 'admin.dashboard', 'label' => __('messages.admin.dashboard'), 'icon' => 'M3 12l9-9 9 9M5 10v10h14V10'],
        ['can' => 'products.view', 'route' => 'admin.products.index', 'label' => __('messages.admin.products'), 'icon' => 'M20 7L12 3 4 7m16 0l-8 4m8-4v10l-8 4m0-14L4 7m8 4v10m0-10L4 7v10l8 4'],
        ['can' => 'fitments.view', 'route' => 'admin.fitments.index', 'label' => __('messages.admin.fitments'), 'icon' => 'M9 12h6m-6 4h6m-6-8h6M5 4h14a2 2 0 012 2v14l-4-2-4 2-4-2-4 2V6a2 2 0 012-2z'],
        ['can' => 'vehicles.view', 'route' => 'admin.vehicles.index', 'label' => __('messages.admin.vehicles'), 'icon' => 'M3 13l2-7h14l2 7M5 13h14v6H5v-6zM7 17h.01M17 17h.01'],
        ['can' => 'vehicles.view', 'route' => 'admin.vehicle-makes.index', 'label' => __('messages.admin.vehicle_makes'), 'icon' => 'M5 13l4 4L19 7'],
        ['can' => 'vehicles.view', 'route' => 'admin.vehicle-models.index', 'label' => __('messages.admin.vehicle_models'), 'icon' => 'M5 13l4 4L19 7'],
        ['can' => 'brands.view', 'route' => 'admin.brands.index', 'label' => __('messages.admin.brands'), 'icon' => 'M5 7h14l-1.5 12h-11L5 7zM9 7V5a3 3 0 016 0v2'],
        ['can' => 'categories.view', 'route' => 'admin.categories.index', 'label' => __('messages.admin.categories'), 'icon' => 'M4 6h16M4 12h16M4 18h16'],
        ['can' => 'orders.view', 'route' => 'admin.orders.index', 'label' => __('messages.admin.orders'), 'icon' => 'M9 5h6a2 2 0 012 2v12l-5-3-5 3V7a2 2 0 012-2z'],
        ['can' => 'orders.view', 'route' => 'admin.installments.index', 'label' => __('messages.admin.installments_page.nav'), 'icon' => 'M12 8c-1.7 0-3 .9-3 2s1.3 2 3 2 3 .9 3 2-1.3 2-3 2m0-8V6m0 12v-2M21 12a9 9 0 11-18 0 9 9 0 0118 0z'],
        ['can' => 'bookings.view', 'route' => 'admin.bookings.index', 'label' => __('messages.admin.bookings'), 'icon' => 'M8 7V3m8 4V3M5 11h14M5 7h14a2 2 0 012 2v10a2 2 0 01-2 2H5a2 2 0 01-2-2V9a2 2 0 012-2z'],
        ['can' => 'customers.view', 'route' => 'admin.customers.index', 'label' => __('messages.admin.customers'), 'icon' => 'M16 11a4 4 0 11-8 0 4 4 0 018 0zM12 14c-4 0-7 2-7 5v1h14v-1c0-3-3-5-7-5z'],
        ['can' => 'branches.view', 'route' => 'admin.branches.index', 'label' => __('messages.admin.branches'), 'icon' => 'M3 21V8l9-5 9 5v13M9 21V12h6v9'],
        ['can' => 'governorates.view', 'route' => 'admin.governorates.index', 'label' => __('messages.admin.governorates'), 'icon' => 'M12 2C8 6 6 9 6 12c0 4 3 7 6 10 3-3 6-6 6-10 0-3-2-6-6-10zm0 12a2 2 0 100-4 2 2 0 000 4z'],
        ['can' => 'services.view', 'route' => 'admin.services.index', 'label' => __('messages.admin.services'), 'icon' => 'M11 3.05A9 9 0 1020.95 13M20.95 13H11V3.05'],
        ['can' => 'offers.view', 'route' => 'admin.offers.index', 'label' => __('messages.admin.offers'), 'icon' => 'M7 7h.01M7 3h5l9 9-9 9-9-9V3z'],
        ['can' => 'flash_sales.view', 'route' => 'admin.flash-sales.index', 'label' => __('messages.admin.flash_sales'), 'icon' => 'M13 10V3L4 14h7v7l9-11h-7z'],
        ['can' => 'articles.view', 'route' => 'admin.articles.index', 'label' => __('messages.admin.articles'), 'icon' => 'M19 20H5a2 2 0 01-2-2V6a2 2 0 012-2h9l5 5v9a2 2 0 01-2 2zM9 12h6M9 16h6'],
        ['can' => 'dashboard.view', 'route' => 'admin.reports.index', 'label' => __('messages.admin.reports'), 'icon' => 'M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z'],
        ['can' => 'reviews.view', 'route' => 'admin.reviews.index', 'label' => __('messages.admin.reviews'), 'icon' => 'M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.914c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.196-1.539-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.783-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z'],
        ['can' => 'contact_messages.view', 'route' => 'admin.contact-messages.index', 'label' => __('messages.admin.contact_messages'), 'icon' => 'M3 8l9 6 9-6M5 5h14a2 2 0 012 2v10a2 2 0 01-2 2H5a2 2 0 01-2-2V7a2 2 0 012-2z', 'badge' => \App\Models\ContactMessage::where('status', 'new')->count()],
        ['can' => 'daftra_logs.view', 'route' => 'admin.daftra-logs.index', 'label' => __('messages.admin.daftra_logs'), 'icon' => 'M4 4v16h16M8 16l3-4 3 3 4-6'],
        ['can' => 'whatsapp.view', 'route' => 'admin.whatsapp-templates.index', 'label' => __('messages.admin.whatsapp'), 'icon' => 'M20 12a8 8 0 11-15.5-3M4 4l1.5 5L11 8'],
        ['can' => 'whatsapp.view', 'route' => 'admin.whatsapp-connection.index', 'label' => __('messages.admin.wa_connection'), 'icon' => 'M12 4v4m0 8v4M4 12h4m8 0h4M7 7h3v3H7zM14 14h3v3h-3z'],
        ['can' => 'whatsapp.view', 'route' => 'admin.whatsapp-logs.index', 'label' => __('messages.admin.whatsapp_logs'), 'icon' => 'M20 12a8 8 0 11-15.5-3M4 4l1.5 5L11 8'],
        ['can' => 'payment_gateways.view', 'route' => 'admin.payment-gateways.index', 'label' => __('messages.admin.payment_gateways'), 'icon' => 'M3 10h18M5 6h14a2 2 0 012 2v8a2 2 0 01-2 2H5a2 2 0 01-2-2V8a2 2 0 012-2zM7 15h4'],
        ['can' => 'admins.view', 'route' => 'admin.admins.index', 'label' => __('messages.admin.admins'), 'icon' => 'M12 4a4 4 0 100 8 4 4 0 000-8zM4 20c0-4 4-6 8-6s8 2 8 6'],
        ['can' => 'roles.view', 'route' => 'admin.roles.index', 'label' => __('messages.admin.roles'), 'icon' => 'M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7l8-4z'],
        ['can' => 'audit_logs.view', 'route' => 'admin.audit-logs.index', 'label' => __('messages.admin.audit_logs'), 'icon' => 'M9 12h6M9 16h6M7 3h7l5 5v13H7z'],
        ['can' => 'products.import', 'route' => 'admin.products.import', 'label' => __('messages.admin.import.nav'), 'icon' => 'M4 16v2a2 2 0 002 2h12a2 2 0 002-2v-2M12 4v12m0-12l-4 4m4-4l4 4'],
        ['can' => 'tire_specs.view', 'route' => 'admin.tire-specs.index', 'params' => ['type' => 'width'], 'key' => 'tire-specs.width', 'label' => __('messages.admin.tire_specs.titles.width'), 'icon' => 'M3 12h18M7 8l-4 4 4 4m10-8l4 4-4 4'],
        ['can' => 'tire_specs.view', 'route' => 'admin.tire-specs.index', 'params' => ['type' => 'aspect_ratio'], 'key' => 'tire-specs.aspect_ratio', 'label' => __('messages.admin.tire_specs.titles.aspect_ratio'), 'icon' => 'M12 3v18M8 7l4-4 4 4M8 17l4 4 4-4'],
        ['can' => 'tire_specs.view', 'route' => 'admin.tire-specs.index', 'params' => ['type' => 'rim_diameter'], 'key' => 'tire-specs.rim_diameter', 'label' => __('messages.admin.tire_specs.titles.rim_diameter'), 'icon' => 'M12 21a9 9 0 100-18 9 9 0 000 18zm0-6a3 3 0 100-6 3 3 0 000 6z'],
        ['can' => 'tire_specs.view', 'route' => 'admin.tire-specs.index', 'params' => ['type' => 'load_index'], 'key' => 'tire-specs.load_index', 'label' => __('messages.admin.tire_specs.titles.load_index'), 'icon' => 'M12 3v3m0 0a3 3 0 00-3 3v1h6V9a3 3 0 00-3-3zM6 10l-2 9h16l-2-9'],
        ['can' => 'tire_specs.view', 'route' => 'admin.tire-specs.index', 'params' => ['type' => 'speed_rating'], 'key' => 'tire-specs.speed_rating', 'label' => __('messages.admin.tire_specs.titles.speed_rating'), 'icon' => 'M13 10V3L4 14h7v7l9-11h-7z'],
        ['can' => 'tire_specs.view', 'route' => 'admin.tire-sizes.index', 'key' => 'tire-sizes', 'label' => __('messages.admin.tire_specs.titles.sizes'), 'icon' => 'M4 7h16M4 12h16M4 17h10'],
        ['can' => 'settings.view', 'route' => 'admin.settings.index', 'label' => __('messages.admin.settings'), 'icon' => 'M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065zM15 12a3 3 0 11-6 0 3 3 0 016 0z'],
    ];
    if (! \App\Integrations\Daftra::isEnabled()) {
        $nav = array_values(array_filter($nav, fn ($i) => $i['route'] !== 'admin.daftra-logs.index'));
    }
    // distinct outline icons for links that shared one (makes/models, WhatsApp pages…)
    $iconFor = [
        'admin.categories.index' => 'M4 5a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1H5a1 1 0 01-1-1V5zm10 0a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1h-4a1 1 0 01-1-1V5zM4 15a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1H5a1 1 0 01-1-1v-4zm10 0a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1h-4a1 1 0 01-1-1v-4z',
        'admin.fitments.index' => 'M13.828 10.172a4 4 0 00-5.656 0l-4 4a4 4 0 105.656 5.656l1.102-1.101m-.758-4.899a4 4 0 005.656 0l4-4a4 4 0 00-5.656-5.656l-1.1 1.1',
        'admin.vehicle-makes.index' => 'M3 21h18M5 21V7l7-4 7 4v14M9 9h1m4 0h1M9 13h1m4 0h1M9 17h1m4 0h1',
        'admin.vehicle-models.index' => 'M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10',
        'admin.services.index' => 'M11.42 15.17L17.25 21A2.652 2.652 0 0021 17.25l-5.877-5.877M11.42 15.17l2.496-3.03c.317-.384.74-.626 1.208-.766M11.42 15.17l-4.655 5.653a2.548 2.548 0 11-3.586-3.586l6.837-5.63m5.108-.233c.55-.164 1.163-.188 1.743-.14a4.5 4.5 0 004.486-6.336l-3.276 3.277a3.004 3.004 0 01-2.25-2.25l3.276-3.276a4.5 4.5 0 00-6.336 4.486c.091 1.076-.071 2.264-.904 2.95l-.102.085',
        'admin.whatsapp-templates.index' => 'M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z',
        'admin.whatsapp-connection.index' => 'M8.111 16.404a5.5 5.5 0 017.778 0M12 20h.01m-7.08-7.071c3.904-3.905 10.236-3.905 14.141 0M1.394 9.393c5.857-5.857 15.355-5.857 21.213 0',
        'admin.whatsapp-logs.index' => 'M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z',
        'admin.admins.index' => 'M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z',
        'admin.audit-logs.index' => 'M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01',
    ];
    $nav = array_map(fn ($i) => isset($iconFor[$i['route']]) && ! isset($i['key']) ? ['icon' => $iconFor[$i['route']]] + $i : $i, $nav);
    $byRoute = collect($nav)->keyBy(fn ($i) => $i['key'] ?? $i['route']);
    // sidebar sections (each a dropdown); a section holding the current page starts open
    $sections = [
        ['key' => 'catalog', 'icon' => 'M20 7L12 3 4 7m16 0l-8 4m8-4v10l-8 4m0-14L4 7m8 4v10m0-10L4 7v10l8 4',
            'routes' => ['admin.products.index', 'admin.products.import', 'admin.brands.index', 'admin.categories.index', 'admin.fitments.index']],
        ['key' => 'vehicles', 'icon' => 'M3 13l2-7h14l2 7M5 13h14v6H5v-6zM7 17h.01M17 17h.01',
            'routes' => ['admin.vehicles.index', 'admin.vehicle-makes.index', 'admin.vehicle-models.index']],
        ['key' => 'tire_specs', 'icon' => 'M12 21a9 9 0 100-18 9 9 0 000 18zm0-6a3 3 0 100-6 3 3 0 000 6z',
            'routes' => ['tire-specs.width', 'tire-specs.aspect_ratio', 'tire-specs.rim_diameter', 'tire-specs.load_index', 'tire-specs.speed_rating', 'tire-sizes']],
        ['key' => 'sales', 'icon' => 'M9 5h6a2 2 0 012 2v12l-5-3-5 3V7a2 2 0 012-2z',
            'routes' => ['admin.orders.index', 'admin.installments.index', 'admin.offers.index', 'admin.flash-sales.index', 'admin.payment-gateways.index']],
        ['key' => 'customers', 'icon' => 'M16 11a4 4 0 11-8 0 4 4 0 018 0zM12 14c-4 0-7 2-7 5v1h14v-1c0-3-3-5-7-5z',
            'routes' => ['admin.customers.index', 'admin.bookings.index', 'admin.reviews.index', 'admin.contact-messages.index']],
        ['key' => 'locations', 'icon' => 'M3 21V8l9-5 9 5v13M9 21V12h6v9',
            'routes' => ['admin.branches.index', 'admin.governorates.index', 'admin.services.index']],
        ['key' => 'content', 'icon' => 'M19 20H5a2 2 0 01-2-2V6a2 2 0 012-2h9l5 5v9a2 2 0 01-2 2zM9 12h6M9 16h6',
            'routes' => ['admin.articles.index', 'admin.reports.index']],
        ['key' => 'whatsapp', 'icon' => 'M20 12a8 8 0 11-15.5-3M4 4l1.5 5L11 8',
            'routes' => ['admin.whatsapp-templates.index', 'admin.whatsapp-connection.index', 'admin.whatsapp-logs.index']],
        ['key' => 'system', 'icon' => 'M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7l8-4z',
            'routes' => ['admin.admins.index', 'admin.roles.index', 'admin.audit-logs.index', 'admin.daftra-logs.index', 'admin.settings.index']],
    ];
@endphp
<aside
    class="fixed inset-y-0 {{ app()->getLocale() === 'ar' ? 'right-0' : 'left-0' }} w-64 bg-stone-900 border-{{ app()->getLocale() === 'ar' ? 'l' : 'r' }} border-stone-800 hidden lg:flex flex-col z-30">
    <div class="h-16 flex items-center justify-center border-b border-stone-800 px-4">
        <div class="flex items-center gap-2">
            <div class="w-8 h-8 rounded-lg bg-yellow-500 flex items-center justify-center">
                <span class="text-stone-950 font-extrabold">M</span>
            </div>
            <div>
                <div class="text-sm font-extrabold text-yellow-500 leading-none">Iraq Max Tire</div>
                <div class="text-[10px] text-stone-500">{{ __('messages.admin.dashboard') }}</div>
            </div>
        </div>
    </div>
    <nav class="nice-scroll flex-1 overflow-y-auto py-4 px-3 space-y-1 text-sm" aria-label="{{ __('messages.admin.dashboard') }}">
        @php
            $can = fn ($i) => auth('admin')->user()?->can($i['can']);
            $dash = $byRoute->get('admin.dashboard');
        @endphp

        @if ($dash && $can($dash))
            @php $active = request()->routeIs('admin.dashboard'); @endphp
            <a href="{{ route('admin.dashboard') }}" @if ($active) aria-current="page" @endif
                class="flex items-center gap-3 px-3 py-2.5 rounded-xl transition {{ $active ? 'bg-yellow-500 text-stone-950 font-bold' : 'text-stone-300 hover:bg-stone-800 hover:text-yellow-500' }}">
                <svg class="w-5 h-5 shrink-0" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="{{ $dash['icon'] }}" /></svg>
                <span class="flex-1">{{ $dash['label'] }}</span>
            </a>
        @endif

        @foreach ($sections as $section)
            @php
                $items = collect($section['routes'])->map(fn ($r) => $byRoute->get($r))->filter()->filter($can)->values();
                if ($items->isEmpty()) continue;
                $hasActive = $items->contains(fn ($i) => request()->routeIs($i['route']) && collect($i['params'] ?? [])->every(fn ($v, $k) => request()->route($k) === $v));
                $badge = $items->sum(fn ($i) => (int) ($i['badge'] ?? 0));
            @endphp
            {{-- open state comes only from the current page (no remembered state) --}}
            <div x-data="{ open: {{ $hasActive ? 'true' : 'false' }} }">
                <button type="button" @click="open = !open" :aria-expanded="open.toString()" aria-controls="nav-{{ $section['key'] }}"
                    class="w-full flex items-center gap-3 px-3 py-2.5 rounded-xl transition text-start"
                    :class="open ? 'bg-stone-800 text-yellow-400' : '{{ $hasActive ? 'text-yellow-400' : 'text-stone-200' }} hover:bg-stone-800 hover:text-yellow-400'">
                    <svg class="w-5 h-5 shrink-0" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="{{ $section['icon'] }}" /></svg>
                    <span class="flex-1 font-bold">{{ __('messages.admin.nav_groups.' . $section['key']) }}</span>
                    @if ($badge > 0)
                        <span x-show="!open" class="px-1.5 min-w-5 text-center rounded-full text-[10px] font-bold bg-red-500 text-white">{{ $badge }}</span>
                    @endif
                    <svg class="w-4 h-4 shrink-0 transition-transform duration-200" :class="open ? 'rotate-180' : ''" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M6 9l6 6 6-6" /></svg>
                </button>
                <div id="nav-{{ $section['key'] }}" x-show="open" x-collapse @if (! $hasActive) x-cloak @endif
                    class="mt-1 mb-2 ms-5 ps-3 border-s border-stone-700 space-y-0.5">
                    @foreach ($items as $item)
                        @php $active = request()->routeIs($item['route']) && collect($item['params'] ?? [])->every(fn ($v, $k) => request()->route($k) === $v); @endphp
                        <a href="{{ route($item['route'], $item['params'] ?? []) }}" @if ($active) aria-current="page" @endif
                            class="group flex items-center gap-2.5 px-3 py-2 rounded-lg transition {{ $active ? 'bg-yellow-500 text-stone-950 font-bold' : 'text-stone-400 hover:bg-stone-800 hover:text-yellow-500' }}">
                            <svg class="w-4 h-4 shrink-0 {{ $active ? '' : 'text-stone-500 group-hover:text-yellow-500' }}" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="{{ $item['icon'] }}" /></svg>
                            <span class="flex-1">{{ $item['label'] }}</span>
                            @if (!empty($item['badge']))
                                <span class="px-1.5 min-w-5 text-center rounded-full text-[10px] font-bold bg-red-500 text-white">{{ $item['badge'] }}</span>
                            @endif
                        </a>
                    @endforeach
                </div>
            </div>
        @endforeach
    </nav>
    <div class="p-3 border-t border-stone-800 text-xs text-stone-500">
        v1.0 · {{ now()->year }}
    </div>
</aside>