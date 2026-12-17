<?php

namespace App\Services;

use App\Integrations\Daftra;
use App\Models\Booking;
use App\Models\DaftraSyncLog;
use Illuminate\Support\Facades\Log;
use Throwable;

class DaftraBookingSyncService
{
    public function __construct(private readonly Daftra $daftra) {}

    /**
     * Push a standalone booking (not linked to an order) to Daftra as a sales invoice.
     * Skips if already synced or if the booking belongs to an order (handled by DaftraOrderSyncService).
     */
    public function push(Booking $booking): void
    {
        if ($booking->daftra_invoice_id || $booking->order_id) {
            return;
        }

        $booking->loadMissing(['customer', 'service.translations', 'branch.translations']);

        $log = DaftraSyncLog::create([
            'syncable_type' => Booking::class,
            'syncable_id'   => $booking->id,
            'action'        => 'create_invoice',
            'status'        => 'pending',
            'payload'       => $this->buildPayload($booking),
            'attempts'      => 0,
        ]);

        try {
            $payload = $this->buildPayload($booking, $this->resolveClient($booking));
            $invoice = $this->daftra->pushOrder($payload['Invoice'], $payload['InvoiceItem'],
                fn (string $id) => $booking->update(['daftra_invoice_id' => $id]));

            $log->update([
                'status'   => 'success',
                'response' => \Illuminate\Support\Arr::only($invoice, DaftraOrderSyncService::META),
                'attempts' => $log->attempts + 1,
            ]);
        } catch (Throwable $e) {
            $log->update([
                'status'   => 'failed',
                'response' => ['error' => $e->getMessage()],
                'attempts' => $log->attempts + 1,
            ]);

            Log::error('DaftraBookingSync: failed to push booking', [
                'booking_id' => $booking->id,
                'error'      => $e->getMessage(),
            ]);

            \App\Support\AdminAlert::send('daftra_failed', 'daftra_logs.view', ['reference' => $booking->reference, 'once' => $booking->reference],
                route('admin.daftra-logs.index', ['status' => 'failed']), everyMinutes: 1440);

            throw $e;
        }
    }

    private function resolveClient(Booking $booking): int
    {
        $customer = $booking->customer;
        $id = (int) ($customer?->daftra_id ?: $this->daftra->findOrCreateClient([
            'name' => $booking->customer_name ?? $customer?->name,
            'email' => $booking->customer_email ?? $customer?->email,
            'phone' => $booking->customer_phone ?? $customer?->phone,
        ]));
        if ($customer && !$customer->daftra_id) {
            $customer->update(['daftra_id' => (string) $id]);
        }

        return $id;
    }

    private function buildPayload(Booking $booking, ?int $clientId = null): array
    {
        return [
            'Invoice' => [
                'client_id' => $clientId,
                'date' => ($booking->scheduled_at ?? now())->format('Y-m-d'),
                'po_number' => $booking->reference,
                'notes' => trim($booking->reference . "\n" . $booking->customer_notes),
            ],
            'InvoiceItem' => [[
                'item' => $booking->service?->name ?? 'Service',
                'unit_price' => (float) ($booking->service?->price ?? 0),
                'quantity' => 1,
            ]],
        ];
    }
}
