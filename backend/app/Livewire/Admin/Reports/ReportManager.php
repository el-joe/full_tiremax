<?php

namespace App\Livewire\Admin\Reports;

use App\Models\Booking;
use App\Models\Cart;
use App\Models\Customer;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\ProductView;
use Carbon\CarbonPeriod;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Livewire\Attributes\Layout;
use Livewire\Attributes\Url;
use Livewire\Component;

class ReportManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    public const TABS = ['sales', 'products', 'customers', 'bookings', 'revenue'];

    #[Url(as: 'tab', keep: false)]
    public string $tab = 'sales';
    #[Url(as: 'from', keep: false)]
    public string $from = '';
    #[Url(as: 'to', keep: false)]
    public string $to = '';

    public function mount(): void
    {
        $this->authorizePermission('reports.view');
        $this->from = $this->validDate($this->from) ?? now()->subDays(29)->toDateString();
        $this->to = $this->validDate($this->to) ?? now()->toDateString();
    }

    public function preset(int $days): void
    {
        $this->from = now()->subDays(max(1, min(366, $days)) - 1)->toDateString();
        $this->to = now()->toDateString();
    }

    private function validDate(string $d): ?string
    {
        return preg_match('/^\d{4}-\d{2}-\d{2}$/', $d) && strtotime($d) ? $d : null;
    }

    /** @return array{0: string, 1: string} inclusive day range, swapped when entered backwards */
    private function range(): array
    {
        $days = [$this->validDate($this->from) ?? now()->subDays(29)->toDateString(), $this->validDate($this->to) ?? now()->toDateString()];
        sort($days);

        return [$days[0] . ' 00:00:00', $days[1] . ' 23:59:59'];
    }

    private function money(): bool
    {
        return (bool) auth('admin')->user()?->can('reports.financial');
    }

    private function tab(): string
    {
        $tab = in_array($this->tab, self::TABS, true) ? $this->tab : 'sales';

        return $tab === 'revenue' && !$this->money() ? 'sales' : $tab;
    }

    /**
     * @return array{cards: array<string, int|float|string>, tables: array<string, array{cols: string[], rows: Collection}>, series?: array}
     */
    private function data(): array
    {
        [$from, $to] = $this->range();
        $money = $this->money();
        $orders = fn () => Order::query()->whereBetween('placed_at', [$from, $to]);
        $sold = fn () => $orders()->whereNotIn('status', [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED]);
        $hideMoney = fn (Collection $rows) => $money ? $rows : $rows->map(fn ($r) => collect($r)->except(['total', 'cost', 'profit'])->all());
        $t = fn (string $k) => __("messages.admin.reports_page.$k");

        switch ($this->tab()) {
            case 'products':
                $items = OrderItem::query()->join('orders', 'orders.id', '=', 'order_items.order_id')->whereNull('orders.deleted_at')
                    ->whereBetween('orders.placed_at', [$from, $to])->whereNotIn('orders.status', [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED]);
                $views = ProductView::whereBetween('created_at', [$from, $to])->selectRaw('product_id, COUNT(*) views, COUNT(DISTINCT COALESCE(customer_id, ip)) visitors')
                    ->groupBy('product_id')->orderByDesc('views')->limit(20)->get();
                $names = \App\Models\Product::withTrashed()->with('translations')->whereIn('id', $views->pluck('product_id'))->get()->keyBy('id');

                return [
                    'cards' => ['units' => (int) (clone $items)->sum('order_items.quantity'), 'views' => ProductView::whereBetween('created_at', [$from, $to])->count()],
                    'tables' => [
                        'best_sellers' => ['rows' => $hideMoney((clone $items)->selectRaw('order_items.product_name name, order_items.product_sku sku, SUM(order_items.quantity) quantity, SUM(order_items.total) total')
                            ->groupBy('order_items.product_name', 'order_items.product_sku')->orderByDesc('quantity')->limit(20)->get()->map->toArray())],
                        'most_viewed' => ['rows' => $views->filter(fn ($v) => $names->has($v->product_id))->map(fn ($v) => ['name' => $names[$v->product_id]->name, 'sku' => $names[$v->product_id]->sku, 'views' => (int) $v->views, 'visitors' => (int) $v->visitors])->values()],
                    ],
                ];

            case 'customers':
                $top = $sold()->selectRaw('COALESCE(phone_normalized, customer_phone) phone, MAX(customer_name) name, COUNT(*) orders, SUM(total) total')
                    ->groupByRaw('COALESCE(phone_normalized, customer_phone)');
                $buyers = DB::query()->fromSub((clone $top)->toBase(), 'b');

                return [
                    'cards' => [
                        'new_customers' => Customer::whereBetween('created_at', [$from, $to])->count(),
                        'buyers' => (clone $buyers)->count(),
                        'returning' => (clone $buyers)->where('orders', '>', 1)->count(),
                        'open_carts' => Cart::whereHas('items', fn ($q) => $q->whereBetween('updated_at', [$from, $to]))->count(),
                    ],
                    'tables' => [
                        'top_customers' => ['rows' => $hideMoney((clone $top)->orderByDesc('total')->limit(20)->get()->map(fn ($r) => ['name' => $r->name, 'phone' => $r->phone, 'orders' => (int) $r->orders, 'total' => (float) $r->total]))],
                        'by_governorate' => ['rows' => $hideMoney($sold()->with('governorate.translations')->selectRaw('governorate_id, COUNT(*) orders, SUM(total) total')->groupBy('governorate_id')->orderByDesc('orders')->get()
                            ->map(fn ($r) => ['name' => $r->governorate?->name ?? $t('unspecified'), 'orders' => (int) $r->orders, 'total' => (float) $r->total]))],
                    ],
                ];

            case 'bookings':
                $bookings = fn () => Booking::query()->whereBetween('scheduled_at', [$from, $to]);

                return [
                    'cards' => ['bookings' => $bookings()->count(), 'completed' => $bookings()->where('status', Booking::STATUS_COMPLETED)->count(),
                        'cancelled' => $bookings()->where('status', Booking::STATUS_CANCELLED)->count(), 'no_show' => $bookings()->where('status', 'no_show')->count()],
                    'series' => $this->daily($bookings()->selectRaw('DATE(scheduled_at) d, COUNT(*) v')->groupBy('d')->pluck('v', 'd')),
                    'tables' => [
                        'by_service' => ['rows' => $bookings()->with('service.translations')->selectRaw('service_id, COUNT(*) bookings')->groupBy('service_id')->orderByDesc('bookings')->get()->map(fn ($r) => ['name' => $r->service?->name ?? '—', 'bookings' => (int) $r->bookings])],
                        'by_branch' => ['rows' => $bookings()->with('branch.translations')->selectRaw('branch_id, COUNT(*) bookings')->groupBy('branch_id')->orderByDesc('bookings')->get()->map(fn ($r) => ['name' => $r->branch?->name ?? '—', 'bookings' => (int) $r->bookings])],
                    ],
                ];

            case 'revenue':
                $sum = $sold()->selectRaw('COUNT(*) orders, COALESCE(SUM(total),0) total, COALESCE(SUM(discount),0) discount, COALESCE(SUM(shipping_fee),0) shipping')->first();
                // profit only counts lines whose product has a cost, so a missing cost is never shown as pure profit
                $lines = OrderItem::query()->join('orders', 'orders.id', '=', 'order_items.order_id')->join('products', 'products.id', '=', 'order_items.product_id')->whereNull('orders.deleted_at')
                    ->whereBetween('orders.placed_at', [$from, $to])->whereNotIn('orders.status', [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED])->where('products.cost', '>', 0)
                    ->selectRaw('COALESCE(SUM(order_items.total),0) sales, COALESCE(SUM(products.cost * order_items.quantity),0) cost')->first();

                return [
                    'cards' => ['revenue' => (float) $sum->total, 'average_order' => $sum->orders ? (float) $sum->total / $sum->orders : 0.0, 'discounts' => (float) $sum->discount,
                        'gross_profit' => (float) $lines->sales - (float) $lines->cost, 'refunded' => (float) $orders()->where('status', Order::STATUS_REFUNDED)->sum('total')],
                    'series' => $this->daily($sold()->selectRaw('DATE(placed_at) d, SUM(total) v')->groupBy('d')->pluck('v', 'd')),
                    'tables' => [
                        'by_payment' => ['rows' => $sold()->selectRaw('payment_method, COUNT(*) orders, SUM(total) total')->groupBy('payment_method')->orderByDesc('total')->get()->map(fn ($r) => ['name' => __("messages.admin.{$r->payment_method}"), 'orders' => (int) $r->orders, 'total' => (float) $r->total])],
                        'by_month' => ['rows' => $sold()->selectRaw("DATE_FORMAT(placed_at, '%Y-%m') name, COUNT(*) orders, SUM(total) total")->groupBy('name')->orderByDesc('name')->get()->map(fn ($r) => ['name' => $r->name, 'orders' => (int) $r->orders, 'total' => (float) $r->total])],
                    ],
                ];
        }

        return [
            'cards' => ['orders' => $orders()->count(), 'sold' => $sold()->count(), 'cancelled' => $orders()->where('status', Order::STATUS_CANCELLED)->count(),
                'from_daftra' => $orders()->where('source', 'daftra')->count()],
            'series' => $this->daily($orders()->selectRaw('DATE(placed_at) d, COUNT(*) v')->groupBy('d')->pluck('v', 'd')),
            'tables' => [
                'by_status' => ['rows' => $hideMoney($orders()->selectRaw('status, COUNT(*) orders, SUM(total) total')->groupBy('status')->orderByDesc('orders')->get()->map(fn ($r) => ['name' => __("notifications.order_statuses.{$r->status}"), 'orders' => (int) $r->orders, 'total' => (float) $r->total]))],
                'by_type' => ['rows' => $hideMoney($orders()->selectRaw('type, COUNT(*) orders, SUM(total) total')->groupBy('type')->orderByDesc('orders')->get()->map(fn ($r) => ['name' => __("messages.admin.{$r->type}"), 'orders' => (int) $r->orders, 'total' => (float) $r->total]))],
            ],
        ];
    }

    /** One value per day (per month past 92 days), including the days with nothing. */
    private function daily(Collection $byDay): array
    {
        [$from, $to] = $this->range();
        $format = \Carbon\Carbon::parse($from)->diffInDays($to) > 92 ? 'Y-m' : 'Y-m-d';
        $out = [];
        foreach (CarbonPeriod::create(substr($from, 0, 10), substr($to, 0, 10)) as $day) {
            $out[$day->format($format)] = ($out[$day->format($format)] ?? 0) + (float) ($byDay[$day->toDateString()] ?? 0);
        }

        return $out;
    }

    public function export()
    {
        $this->authorizePermission('reports.view');
        $data = $this->data();
        $name = 'report-' . $this->tab() . '-' . substr($this->range()[0], 0, 10) . '_' . substr($this->range()[1], 0, 10) . '.csv';

        return response()->streamDownload(function () use ($data) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF"); // Excel needs the BOM to read Arabic
            // a name starting with = + - @ would run as a formula in Excel
            $safe = fn ($v) => is_string($v) && preg_match('/^[=+\-@]/', $v) ? "'$v" : $v;
            foreach ($data['tables'] as $key => $table) {
                fputcsv($out, [__("messages.admin.reports_page.$key")]);
                if ($first = $table['rows']->first()) {
                    fputcsv($out, array_map(fn ($c) => __("messages.admin.reports_page.cols.$c"), array_keys($first)));
                }
                foreach ($table['rows'] as $row) {
                    fputcsv($out, array_map($safe, array_values($row)));
                }
                fputcsv($out, []);
            }
            fclose($out);
        }, $name, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    #[Layout('components.admin.layout', ['title' => 'Reports'])]
    public function render()
    {
        $this->authorizePermission('reports.view');

        return view('livewire.admin.reports.report-manager', $this->data() + ['active' => $this->tab(), 'money' => $this->money()]);
    }
}
