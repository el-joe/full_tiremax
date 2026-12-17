<div class="space-y-5">
    <h1 class="text-2xl font-bold">{{ __('messages.admin.dashboard') }}</h1>

    <div class="grid grid-cols-2 gap-3 lg:grid-cols-4 lg:gap-4">
        @foreach ([
            ['orders.view', 'cart', __('messages.admin.orders'), number_format($stats['orders_today']), __('messages.admin.today'), 'admin.orders.index'],
            ['bookings.view', 'calendar', __('messages.admin.bookings'), number_format($stats['bookings_today']), __('messages.admin.today'), 'admin.bookings.index'],
            ['reports.financial', 'banknote', __('messages.admin.revenue_month'), number_format($stats['revenue_month']), __('messages.admin.currency'), 'admin.reports.index'],
            ['customers.view', 'users', __('messages.admin.customers'), number_format($stats['customers_total']), null, 'admin.customers.index'],
        ] as [$perm, $icon, $label, $value, $sub, $route])
            @can($perm)
                <a href="{{ route($route) }}" class="adm-card flex items-start justify-between gap-3 p-4 transition-colors hover:border-muted">
                    <span class="min-w-0">
                        <span class="block text-sm text-muted">{{ $label }}</span>
                        <span class="tabular mt-1 block text-2xl leading-tight font-bold">{{ $value }}</span>
                        @if ($sub)<span class="text-xs text-muted">{{ $sub }}</span>@endif
                    </span>
                    <span class="adm-icon-tile max-sm:hidden"><x-admin.icon :name="$icon" :size="20" /></span>
                </a>
            @endcan
        @endforeach
    </div>

    <div class="grid gap-4 lg:grid-cols-3">
        @can('orders.view')
            <section class="adm-card p-5 lg:col-span-2">
                <h2 class="adm-card-title mb-4">{{ __('messages.admin.dash.trend') }}</h2>
                <x-admin.bars :series="$series" :label="__('messages.admin.dash.trend')" />
            </section>
        @endcan
        <section class="adm-card p-5">
            <h2 class="adm-card-title mb-2">{{ __('messages.admin.dash.attention') }}</h2>
            <ul class="divide-y divide-line">
                @forelse ($attention as [$perm, $label, $count, $route])
                    <li><a href="{{ route($route) }}" class="flex items-center justify-between gap-3 py-3 text-sm font-medium hover:text-gold-ink">{{ $label }} <span class="adm-badge adm-badge-amber tabular">{{ number_format($count) }}</span></a></li>
                @empty
                    <li class="flex items-center gap-2 py-3 text-sm text-muted"><x-admin.icon name="check" class="text-success" /> {{ __('messages.admin.dash.all_clear') }}</li>
                @endforelse
            </ul>
        </section>
    </div>

    <div class="grid gap-4 xl:grid-cols-2">
        @can('orders.view')
            <section class="adm-card overflow-hidden">
                <div class="flex items-center justify-between px-5 py-4"><h2 class="adm-card-title">{{ __('messages.admin.dash.latest') }}</h2><a class="adm-link text-sm" href="{{ route('admin.orders.index') }}">{{ __('messages.admin.dash.view_all') }}</a></div>
                @if ($latestOrders->isEmpty()) <x-admin.empty icon="cart" /> @else
                    <div class="adm-table-wrap"><table class="adm-table">
                        <thead><tr><th>{{ __('messages.admin.ref') }}</th><th>{{ __('messages.admin.customer') }}</th><th>{{ __('messages.admin.status') }}</th><th class="text-end">{{ __('messages.admin.total') }}</th></tr></thead>
                        <tbody>
                            @foreach ($latestOrders as $o)
                                <tr>
                                    <td class="font-semibold whitespace-nowrap">{{ $o->reference }}<div class="text-xs font-normal text-muted">{{ $o->created_at->diffForHumans() }}</div></td>
                                    <td>{{ $o->customer_name }} @if ($o->is_guest)<span class="adm-badge">{{ __('messages.admin.guest') }}</span>@endif</td>
                                    <td><x-admin.status :value="$o->status" :label="__('notifications.order_statuses.'.$o->status)" /></td>
                                    <td class="text-end font-semibold whitespace-nowrap">{{ number_format($o->total) }} <span class="text-xs font-normal text-muted">{{ __('messages.admin.currency') }}</span></td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table></div>
                @endif
            </section>
        @endcan

        @can('bookings.view')
            <section class="adm-card overflow-hidden">
                <div class="flex items-center justify-between px-5 py-4"><h2 class="adm-card-title">{{ __('messages.admin.dash.upcoming') }}</h2><a class="adm-link text-sm" href="{{ route('admin.bookings.index') }}">{{ __('messages.admin.dash.view_all') }}</a></div>
                @if ($upcoming->isEmpty()) <x-admin.empty icon="calendar" /> @else
                    <div class="adm-table-wrap"><table class="adm-table">
                        <thead><tr><th>{{ __('messages.admin.date') }}</th><th>{{ __('messages.admin.customer') }}</th><th>{{ __('messages.admin.service') }}</th><th>{{ __('messages.admin.status') }}</th></tr></thead>
                        <tbody>
                            @foreach ($upcoming as $b)
                                <tr>
                                    <td class="font-semibold whitespace-nowrap"><bdi dir="ltr">{{ $b->scheduled_at?->format('Y-m-d H:i') }}</bdi><div class="text-xs font-normal text-muted">{{ $b->reference }}</div></td>
                                    <td>{{ $b->customer_name ?? $b->customer?->name }}</td>
                                    <td>{{ $b->service?->name }}<div class="text-xs text-muted">{{ $b->branch?->name }}</div></td>
                                    <td><x-admin.status :value="$b->status" :label="__('notifications.booking_statuses.'.$b->status)" /></td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table></div>
                @endif
            </section>
        @endcan
    </div>
</div>
