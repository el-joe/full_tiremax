<?php

namespace App\Livewire\Admin\Installments;

use App\Models\OrderInstallment;
use Livewire\Attributes\Layout;
use Livewire\Attributes\Url;
use Livewire\Component;
use Livewire\WithPagination;

class InstallmentManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;
    use WithPagination;

    #[Url(as: 'tab', keep: false)]
    public string $tab = 'all'; // all | late | due_soon | pending | paid | verify

    #[Url(as: 'q', keep: false)]
    public string $search = '';

    public function mount(): void
    {
        $this->authorizePermission('orders.view');
    }

    public function updatingTab(): void
    {
        $this->resetPage();
    }

    public function updatingSearch(): void
    {
        $this->resetPage();
    }

    public function setPaid(int $id, bool $paid = true): void
    {
        $this->authorizePermission('orders.update');
        $i = OrderInstallment::with('order.installments')->findOrFail($id);
        $i->update($paid
            ? ['status' => 'paid', 'paid_at' => now(), 'paid_note' => 'Marked paid by ' . auth('admin')->user()?->name]
            : ['status' => 'pending', 'paid_at' => null, 'paid_note' => null]);

        $all = $i->order->installments()->get();
        $i->order->update(['payment_status' => $all->every(fn ($r) => $r->status === 'paid')
            ? 'paid'
            : ($all->contains(fn ($r) => $r->status === 'paid') ? 'partial' : 'pending')]);
        $this->dispatch('toast', icon: 'success', title: __('messages.success'));
    }

    protected function base()
    {
        return OrderInstallment::query()->with('order')
            ->whereHas('order', fn ($q) => $q->where('status', '!=', 'cancelled'));
    }

    #[Layout('components.admin.layout', ['title' => 'Installments'])]
    public function render()
    {
        $q = $this->base();
        $term = trim($this->search);
        if ($term !== '') {
            $q->whereHas('order', fn ($o) => $o->where('reference', 'like', "%$term%")
                ->orWhere('customer_phone', 'like', "%$term%")->orWhere('customer_name', 'like', "%$term%"));
        }
        match ($this->tab) {
            'late' => $q->late(),
            'paid' => $q->where('status', 'paid'),
            'pending' => $q->where('status', 'pending'),
            'due_soon' => $q->where('status', 'pending')->whereDate('due_date', '>=', now()->toDateString())->whereDate('due_date', '<=', now()->addDays(7)->toDateString()),
            // down payments with an uploaded receipt that nobody confirmed yet
            'verify' => $q->where('sequence', 0)->where('status', 'pending'),
            default => null,
        };

        $sum = fn ($qq) => ['count' => $qq->count(), 'amount' => (float) $qq->sum('amount')];
        $stats = [
            'late' => $sum($this->base()->late()),
            'due_soon' => $sum($this->base()->where('status', 'pending')->whereDate('due_date', '>=', now()->toDateString())->whereDate('due_date', '<=', now()->addDays(7)->toDateString())),
            'verify' => $sum($this->base()->where('sequence', 0)->where('status', 'pending')),
            'paid' => $sum($this->base()->where('status', 'paid')),
        ];

        $items = $q->orderByRaw("status = 'paid'")->orderBy('due_date')->paginate(20);
        return view('livewire.admin.installments.installment-manager', compact('items', 'stats'));
    }
}
