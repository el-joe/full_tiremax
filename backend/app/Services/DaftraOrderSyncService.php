<?php

namespace App\Services;

use App\Integrations\Daftra;
use App\Models\Booking;
use App\Models\DaftraSyncLog;
use App\Models\Order;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Pushes TireMax orders to Daftra as sales invoices and handles related bookings.
 *
 * Responsibilities:
 *  - Find or create the Daftra client for the order's customer.
 *  - Build invoice line items from order items (using products' daftra_id).
 *  - Push the invoice to Daftra and save daftra_invoice_id/url on the Order.
 *  - If the order has bookings, confirm/create them in TireMax.
 *  - Log every attempt to daftra_sync_logs.
 */
class DaftraOrderSyncService
{
    /** What is kept of a Daftra invoice on our side. */
    public const META = ['id', 'no', 'client_id', 'date', 'payment_status', 'summary_total', 'summary_paid', 'summary_unpaid', 'invoice_html_url', 'invoice_pdf_url'];

    public function __construct(private readonly Daftra $daftra) {}

    // ──────────────────────────────────────────────────────────────────────────
    // Push a single order
    // ──────────────────────────────────────────────────────────────────────────

    /**
     * Push an order to Daftra as a sales invoice.
     * Skips orders that already have a daftra_invoice_id.
     *
     * @throws Throwable on fatal errors (caller decides whether to abort or log-and-continue)
     */
    public function push(Order $order): void
    {
        if ($order->daftra_invoice_id) {
            return; // Already synced
        }

        $order->loadMissing(['customer', 'items.product.translations', 'bookings.service.translations']);

        $log = DaftraSyncLog::create([
            'order_id' => $order->id,
            'action'   => 'create_invoice',
            'status'   => 'pending',
            'payload'  => $this->buildInvoicePayload($order),
            'attempts' => 0,
        ]);

        try {
            $payload = $this->buildInvoicePayload($order, $this->resolveClient($order));
            $log->update(['payload' => $payload]);
            $invoice = $this->daftra->pushOrder($payload['Invoice'], $payload['InvoiceItem'],
                fn (string $id) => $order->update(['daftra_invoice_id' => $id]));
            $order->update([
                'daftra_invoice_url' => $invoice['invoice_html_url'] ?? null,
                'daftra_meta' => \Illuminate\Support\Arr::only($invoice, self::META),
            ]);

            // 4. Handle bookings
            $this->handleBookings($order);

            $log->update([
                'status'   => 'success',
                'response' => \Illuminate\Support\Arr::only($invoice, self::META),
                'attempts' => $log->attempts + 1,
            ]);
        } catch (Throwable $e) {
            $log->update([
                'status'   => 'failed',
                'response' => ['error' => $e->getMessage()],
                'attempts' => $log->attempts + 1,
            ]);

            Log::error('DaftraOrderSync: failed to push order', [
                'order_id' => $order->id,
                'error'    => $e->getMessage(),
            ]);

            \App\Support\AdminAlert::send('daftra_failed', 'daftra_logs.view', ['reference' => $order->reference, 'once' => $order->reference],
                route('admin.daftra-logs.index', ['status' => 'failed']), everyMinutes: 1440);

            throw $e;
        }
    }

    /**
     * Push all orders that have not been synced to Daftra yet.
     */
    public function pushPendingOrders(?callable $onEach = null): array
    {
        $synced = $failed = 0;

        Order::whereNull('daftra_invoice_id')
            ->whereIn('status', [
                Order::STATUS_CONFIRMED,
                Order::STATUS_PROCESSING,
                Order::STATUS_SHIPPED,
                Order::STATUS_DELIVERED,
                Order::STATUS_COMPLETED,
            ])
            ->with(['customer', 'items.product', 'bookings.service'])
            ->chunkById(50, function (\Illuminate\Database\Eloquent\Collection $orders) use (&$synced, &$failed, $onEach) {
                /** @var Order $order */
                foreach ($orders as $order) {
                    try {
                        $this->push($order);
                        $synced++;
                    } catch (Throwable $e) {
                        $failed++;
                    }

                    if ($onEach) {
                        $onEach($order, $e ?? null);
                    }
                    unset($e);
                }
            });

        return ['synced' => $synced, 'failed' => $failed];
    }

    // ──────────────────────────────────────────────────────────────────────────
    // Helpers
    // ──────────────────────────────────────────────────────────────────────────

    private function resolveClient(Order $order): int
    {
        $customer = $order->customer;
        // the id we already know for this account or this phone, before searching
        $known = $customer?->daftra_id ?: Order::where('phone_normalized', $order->phone_normalized)->whereNotNull('phone_normalized')
            ->whereNotNull('daftra_meta->client_id')->latest('id')->first()?->daftra_meta['client_id'] ?? null;
        $id = $known ? (int) $known : $this->daftra->findOrCreateClient([
            'name' => $order->customer_name,
            'email' => $order->customer_email ?? $customer?->email,
            'phone' => $order->customer_phone,
            'address' => $order->shipping_address ?? $customer?->address,
        ]);
        if ($customer && !$customer->daftra_id) {
            $customer->update(['daftra_id' => (string) $id]);
        }

        return $id;
    }

    /** Field names follow Daftra's "Add New Invoice" API: `discount` there is a percentage, so the amount goes in discount_amount. */
    private function buildInvoicePayload(Order $order, ?int $clientId = null): array
    {
        $items = $order->items->map(fn ($i) => array_filter([
            'product_id' => $i->product?->daftra_id,
            'item' => $i->product_name,
            'description' => $i->product_sku,
            'unit_price' => (float) $i->unit_price,
            'quantity' => $i->quantity,
        ], fn ($v) => $v !== null))->all();
        foreach ($order->bookings as $booking) {
            if ($booking->service) {
                $items[] = ['item' => $booking->service->name, 'description' => $booking->reference, 'unit_price' => 0, 'quantity' => 1];
            }
        }
        if ($order->installation_fee > 0) {
            $items[] = ['item' => __('messages.admin.installation_fee', [], 'ar'), 'unit_price' => (float) $order->installation_fee, 'quantity' => 1];
        }

        return [
            'Invoice' => [
                'client_id' => $clientId,
                'date' => ($order->placed_at ?? now())->format('Y-m-d'),
                'po_number' => $order->reference,
                'notes' => trim($order->reference . "\n" . $order->notes),
                'discount_amount' => (float) $order->discount,
                'shipping_amount' => (float) $order->shipping_fee,
            ],
            'InvoiceItem' => array_values($items),
        ];
    }

    /**
     * Pull recent invoices from Daftra: payment status of the ones we know, and a completed order for each one created
     * directly in Daftra, so shop-floor sales reach the reports and the WhatsApp follow-ups too.
     *
     * @return array{imported: int, updated: int}
     */
    public function pullInvoices(int $days = 7): array
    {
        $done = ['imported' => 0, 'updated' => 0];
        $page = 1;
        do {
            $res = $this->daftra->listInvoices($page, 50, ['recursive' => 1, 'date_from' => now()->subDays($days)->toDateString()]);
            foreach ($res['data'] ?? [] as $row) {
                $invoice = $row['Invoice'] ?? $row;
                $id = (string) ($invoice['id'] ?? '');
                if ($id === '' || ($invoice['draft'] ?? false) || Booking::where('daftra_invoice_id', $id)->exists()) {
                    continue;
                }
                $paid = (float) ($invoice['summary_total'] ?? 0) > 0 && (float) ($invoice['summary_unpaid'] ?? 1) <= 0;
                $order = Order::withTrashed()->where('daftra_invoice_id', $id)->first();
                if ($order) {
                    $order->update(['daftra_meta' => \Illuminate\Support\Arr::only($invoice, self::META) + ($order->daftra_meta ?? [])]
                        + (isset($invoice['invoice_html_url']) ? ['daftra_invoice_url' => $invoice['invoice_html_url']] : [])
                        + ($paid ? ['payment_status' => 'paid'] : []));
                    $done['updated']++;
                } elseif ($this->importInvoice($id, $invoice, $row, $paid)) {
                    $done['imported']++;
                }
            }
        } while ($page++ < (int) ($res['pagination']['page_count'] ?? 1));

        return $done;
    }

    private function importInvoice(string $id, array $invoice, array $row, bool $paid): bool
    {
        $client = $invoice['Client'] ?? $row['Client'] ?? [];
        $phone = ($client['phone1'] ?? null) ?: ($client['phone2'] ?? null);
        if (!\App\Support\Phone::isValidIraqi($phone)) {
            return false; // nobody to follow up with
        }
        $total = (float) ($invoice['summary_total'] ?? 0);
        $date = \Carbon\Carbon::parse($invoice['date'] ?? now());
        $lines = $invoice['InvoiceItem'] ?? $row['InvoiceItem'] ?? [];
        $products = \App\Models\Product::whereIn('daftra_id', array_filter(array_column($lines, 'product_id')))->get()->keyBy('daftra_id');

        \Illuminate\Support\Facades\DB::transaction(function () use ($id, $invoice, $client, $phone, $total, $date, $lines, $products, $paid) {
            $order = Order::create([
                'reference' => 'DF-' . $id,
                'source' => 'daftra',
                'type' => Order::TYPE_BASRA,
                'status' => Order::STATUS_COMPLETED, // sold and handed over at the branch; no stock change, Daftra already did it
                'payment_method' => 'cod',
                'payment_status' => $paid ? 'paid' : 'pending',
                'subtotal' => $total,
                'total' => $total,
                'customer_name' => ($invoice['client_business_name'] ?? null) ?: trim(($invoice['client_first_name'] ?? '') . ' ' . ($invoice['client_last_name'] ?? '')) ?: ($client['business_name'] ?? $phone),
                'customer_phone' => $phone,
                'customer_email' => ($invoice['client_email'] ?? null) ?: null,
                'customer_locale' => 'ar',
                'is_guest' => true,
                'daftra_invoice_id' => $id,
                'daftra_invoice_url' => $invoice['invoice_html_url'] ?? null,
                'daftra_meta' => \Illuminate\Support\Arr::only($invoice, self::META),
                'placed_at' => $date,
                'delivered_at' => $date,
            ]);
            foreach ($lines as $line) {
                $product = $products->get($line['product_id'] ?? null);
                $quantity = max(1, (int) round((float) ($line['quantity'] ?? 1)));
                $order->items()->create([
                    'product_id' => $product?->id,
                    'product_name' => ($line['item'] ?? null) ?: ($product?->name ?? '—'),
                    'product_sku' => $product?->sku ?? '',
                    'quantity' => $quantity,
                    'unit_price' => (float) ($line['unit_price'] ?? 0),
                    'total' => (float) ($line['subtotal'] ?? ($line['unit_price'] ?? 0) * $quantity),
                ]);
            }
        });

        return true;
    }

    /**
     * Confirm pending bookings linked to a just-pushed order.
     * Creates a pending booking record if the order is basra-type but has no booking yet.
     */
    private function handleBookings(Order $order): void
    {
        // Confirm any existing pending bookings for this order
        $order->bookings
            ->where('status', Booking::STATUS_PENDING)
            ->each(fn (Booking $b) => $b->update(['status' => Booking::STATUS_CONFIRMED]));
    }
}
