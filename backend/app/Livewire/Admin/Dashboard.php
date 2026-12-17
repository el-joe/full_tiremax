<?php

namespace App\Livewire\Admin;

use App\Models\Booking;
use App\Models\Customer;
use App\Models\Order;
use App\Models\Product;
use App\Models\Review;
use Livewire\Attributes\Layout;
use Livewire\Component;

class Dashboard extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    #[Layout('components.admin.layout', ['title' => null])]
    public function render()
    {
        $this->authorizePermission('dashboard.view');
        $stats = [
            'orders_today' => Order::whereDate('created_at', today())->count(),
            'orders_pending' => Order::where('status', Order::STATUS_PENDING)->count(),
            'revenue_month' => (float) Order::whereMonth('placed_at', now()->month)
                ->whereYear('placed_at', now()->year)
                ->whereNotIn('status', [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED])
                ->sum('total'),
            'bookings_today' => Booking::whereDate('scheduled_at', today())->count(),
            'low_stock' => Product::where('stock', '>', 0)->whereColumn('stock', '<=', 'low_stock_threshold')->count(),
            'out_of_stock' => Product::where('stock', '<=', 0)->count(),
            'customers_total' => Customer::count(),
        ];

        $latestOrders = Order::latest()->limit(7)->get();
        $upcoming = Booking::with(['customer', 'branch.translations', 'service.translations'])->where('scheduled_at', '>=', now())
            ->whereIn('status', [Booking::STATUS_PENDING, Booking::STATUS_CONFIRMED])->orderBy('scheduled_at')->limit(7)->get();
        $perDay = Order::where('created_at', '>=', today()->subDays(29))->selectRaw('DATE(created_at) d, COUNT(*) v')->groupBy('d')->pluck('v', 'd');
        $series = collect(range(29, 0))->mapWithKeys(fn ($i) => [($d = today()->subDays($i)->toDateString()) => (int) ($perDay[$d] ?? 0)])->all();
        // [permission, label, count, route]
        $attention = array_filter([
            ['orders.view', __('messages.admin.pending_orders'), $stats['orders_pending'], 'admin.orders.index'],
            ['bookings.view', __('messages.admin.dash.pending_bookings'), Booking::where('status', Booking::STATUS_PENDING)->where('scheduled_at', '>=', today())->count(), 'admin.bookings.index'],
            ['products.view', __('messages.admin.low_stock'), $stats['low_stock'], 'admin.products.index'],
            ['products.view', __('messages.admin.out_of_stock'), $stats['out_of_stock'], 'admin.products.index'],
            ['products.view', __('messages.admin.dash.unpriced'), Product::where('is_active', true)->where('price', '<', Product::MIN_PRICE)->count(), 'admin.products.index'],
            ['reviews.view', __('messages.admin.dash.pending_reviews'), Review::where('is_approved', false)->count(), 'admin.reviews.index'],
        ], fn ($a) => $a[2] > 0 && auth('admin')->user()->can($a[0]));

        return view('livewire.admin.dashboard', compact('stats', 'latestOrders', 'upcoming', 'series', 'attention'));
    }
}
