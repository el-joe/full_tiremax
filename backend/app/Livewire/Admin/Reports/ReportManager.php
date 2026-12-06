<?php

namespace App\Livewire\Admin\Reports;

use App\Models\Product;
use App\Models\ProductView;
use Livewire\Attributes\Layout;
use Livewire\Component;

class ReportManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    public string $range = '30'; // days, or 'all'

    public function mount(): void
    {
        $this->authorizePermission('dashboard.view');
    }

    #[Layout('components.admin.layout', ['title' => 'Reports'])]
    public function render()
    {
        $this->authorizePermission('dashboard.view');
        $range = in_array($this->range, ['7', '30', '90', 'all'], true) ? $this->range : '30';

        $counts = ProductView::query()
            ->when($range !== 'all', fn ($q) => $q->where('created_at', '>=', now()->subDays((int) $range)))
            ->selectRaw('product_id, count(*) as views, count(distinct coalesce(customer_id, ip)) as visitors')
            ->groupBy('product_id')->orderByDesc('views')->limit(20)->get();

        $products = Product::withTrashed()->with(['translations', 'brand.translations'])->whereIn('id', $counts->pluck('product_id'))->get()->keyBy('id');
        $rows = $counts->map(fn ($c) => ['product' => $products->get($c->product_id), 'views' => $c->views, 'visitors' => $c->visitors])->filter(fn ($r) => $r['product']);

        return view('livewire.admin.reports.report-manager', compact('rows', 'range'));
    }
}
