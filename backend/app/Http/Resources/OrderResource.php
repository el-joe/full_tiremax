<?php

namespace App\Http\Resources;

use App\Models\Order;
use App\Models\PaymentGateway;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        // products of this order the customer has already reviewed
        $reviewed = $this->relationLoaded('items')
            ? \App\Models\Review::where('order_id', $this->id)->pluck('product_id')->all()
            : [];

        // explicit load: lazy loading is disabled outside production
        $coupon = $this->next_offer_id ? $this->resource->loadMissing('nextOffer')->nextOffer : null;
        $booking = $this->resource->loadMissing('bookings')->bookings->first();

        return [
            'id' => $this->id,
            'reference' => $this->reference,
            'type' => $this->type,
            'status' => $this->status,
            'payment_method' => $this->payment_method,
            'payment_status' => $this->payment_status,
            'subtotal' => (float) $this->subtotal,
            'discount' => (float) $this->discount,
            'shipping_fee' => (float) $this->shipping_fee,
            'installation_fee' => (float) $this->installation_fee,
            'total' => (float) $this->total,
            'down_payment' => $this->down_payment !== null ? (float) $this->down_payment : null,
            'installment_months' => $this->installment_months,
            'installment_amount' => $this->installment_months ? round(((float) $this->total - (float) $this->down_payment) / $this->installment_months) : null,
            'payment_proof_url' => $this->payment_proof ? asset('storage/' . $this->payment_proof) : null,
            'bank_details' => $this->payment_method === 'bank_transfer' && $this->payment_status === 'pending'
                && !in_array($this->status, [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED], true)
                ? (PaymentGateway::bankDetails() ?: null) : null,
            'is_guest' => (bool) $this->is_guest,
            'customer_id' => $this->customer_id,
            'customer_name' => $this->customer_name,
            'customer_phone' => $this->customer_phone,
            'customer_email' => $this->customer_email,
            'shipping_address' => $this->shipping_address,
            'cancellation_reason' => $this->cancellation_reason,
            'tracking_number' => $this->tracking_number,
            'shipping_company' => $this->shipping_company,
            'placed_at' => optional($this->placed_at)->toIso8601String(),
            'next_order_coupon' => $coupon?->is_active ? [
                'code' => $coupon->code,
                'discount_percent' => (float) $coupon->discount_value,
                'expires_at' => $coupon->ends_at?->toIso8601String(),
            ] : null,
            // branch pickup booked at checkout
            'booking' => $booking ? [
                'reference' => $booking->reference,
                'scheduled_at' => $booking->scheduled_at?->toIso8601String(),
                'status' => $booking->status,
            ] : null,
            'governorate' => new GovernorateResource($this->whenLoaded('governorate')),
            'branch' => new BranchResource($this->whenLoaded('branch')),
            'items' => $this->whenLoaded('items', fn() => $this->items->map(fn($i) => [
                'id' => $i->id,
                'product_id' => $i->product_id,
                'product_name' => $i->product_name,
                'product_sku' => $i->product_sku,
                'quantity' => $i->quantity,
                'unit_price' => (float) $i->unit_price,
                'total' => (float) $i->total,
                'image' => $i->relationLoaded('product') ? $i->product?->primaryImageUrl() : null,
                'reviewed' => in_array($i->product_id, $reviewed, true),
            ])),
        ];
    }
}
