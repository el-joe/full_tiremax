<?php

namespace App\Listeners;

use App\Events\BookingCreated;
use App\Events\OrderPlaced;
use App\Events\OrderStatusChanged;
use App\Models\Setting;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Support\Facades\Http;

/**
 * Sends orders and bookings to the external automation tool set in Settings → Webhook.
 * The receiver checks X-TireMax-Signature = "sha256=" + HMAC-SHA256(raw body, webhook_secret).
 */
class SendWebhooks implements ShouldQueue
{
    public bool $afterCommit = true;
    public int $tries = 4;
    public array $backoff = [60, 300, 1800];

    public function shouldQueue(): bool
    {
        return (bool) Setting::getValue('webhook', 'webhook_enabled') && str_starts_with((string) Setting::getValue('webhook', 'webhook_url'), 'https://');
    }

    public function handle(OrderPlaced|OrderStatusChanged|BookingCreated $event): void
    {
        if (!$this->shouldQueue()) {
            return; // switched off while the job was waiting
        }
        if ($event instanceof BookingCreated) {
            $b = $event->booking->loadMissing(['service.translations', 'branch.translations']);
            $name = 'booking.created';
            $data = ['reference' => $b->reference, 'status' => $b->status, 'scheduled_at' => $b->scheduled_at?->toIso8601String(), 'service' => $b->service?->name, 'branch' => $b->branch?->name,
                'customer' => ['name' => $b->customer_name ?? $b->customer?->name, 'phone' => $b->customer_phone ?? $b->customer?->phone]];
        } else {
            $o = $event->order->loadMissing('items.product');
            $name = $event instanceof OrderPlaced ? 'order.created' : 'order.status_changed';
            $data = ['reference' => $o->reference, 'type' => $o->type, 'status' => $o->status, 'previous_status' => $event->from ?? null,
                'total' => (float) $o->total, 'payment_method' => $o->payment_method, 'payment_status' => $o->payment_status,
                'placed_at' => $o->placed_at?->toIso8601String(), 'delivered_at' => $o->delivered_at?->toIso8601String(), 'tracking_number' => $o->tracking_number, 'invoice_url' => $o->invoiceUrl(),
                'customer' => ['name' => $o->customer_name, 'phone' => $o->customer_phone],
                'items' => $o->items->map(fn ($i) => ['sku' => $i->product_sku, 'name' => $i->product_name, 'type' => $i->product?->type, 'quantity' => $i->quantity, 'unit_price' => (float) $i->unit_price])->all()];
        }

        $body = json_encode(['event' => $name, 'sent_at' => now()->toIso8601String(), 'data' => $data], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        Http::timeout(15)->withHeaders([
            'X-TireMax-Event' => $name,
            'X-TireMax-Signature' => 'sha256=' . hash_hmac('sha256', $body, (string) Setting::getValue('webhook', 'webhook_secret')),
        ])->withBody($body, 'application/json')->post((string) Setting::getValue('webhook', 'webhook_url'))->throw();
    }
}
