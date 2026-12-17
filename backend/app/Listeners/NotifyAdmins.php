<?php

namespace App\Listeners;

use App\Events\BookingCreated;
use App\Events\OrderPlaced;
use App\Support\AdminAlert;
use Illuminate\Contracts\Queue\ShouldQueue;

class NotifyAdmins implements ShouldQueue
{
    public bool $afterCommit = true;

    public function handle(OrderPlaced|BookingCreated $event): void
    {
        if ($event instanceof OrderPlaced) {
            AdminAlert::send('new_order', 'orders.view', [
                'reference' => $event->order->reference, 'name' => $event->order->customer_name, 'total' => number_format((float) $event->order->total),
            ], route('admin.orders.index', ['q' => $event->order->reference]));

            return;
        }
        AdminAlert::send('new_booking', 'bookings.view', [
            'reference' => $event->booking->reference, 'name' => $event->booking->customer_name ?? $event->booking->customer?->name ?? '',
            'date' => $event->booking->scheduled_at?->format('Y-m-d H:i') ?? '',
        ], route('admin.bookings.index', ['q' => $event->booking->reference]));
    }
}
