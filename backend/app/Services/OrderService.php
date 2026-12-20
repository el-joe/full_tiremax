<?php

namespace App\Services;

use App\Events\OrderPlaced;
use App\Notifications\OrderPlacedNotification;
use App\Notifications\OrderStatusChangedNotification;
use App\Models\Branch;
use App\Models\Customer;
use App\Models\Governorate;
use App\Models\Offer;
use App\Models\Order;
use App\Models\OrderStatusLog;
use App\Models\Payment;
use App\Models\Product;
use App\Models\Service;
use App\Models\Setting;
use App\Support\ApiException;
use App\Support\Actor;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class OrderService
{
    /** Customer-facing status tabs mapped onto the underlying order statuses. */
    public const STATUS_GROUPS = [
        'processing' => [Order::STATUS_PENDING, Order::STATUS_CONFIRMED, Order::STATUS_PROCESSING],
        'on_the_way' => [Order::STATUS_SHIPPED],
        'delivered' => [Order::STATUS_DELIVERED, Order::STATUS_COMPLETED],
        'cancelled' => [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED],
    ];

    public function __construct(
        protected CartService $cartService,
        protected PaymentService $paymentService,
        protected BookingService $bookingService,
    ) {}


    public function paginateForCustomer(Customer $customer, array $filters = []): LengthAwarePaginator
    {
        $query = $customer->orders()
            ->with(['items.product.images', 'governorate', 'governorate.translations', 'branch', 'branch.translations', 'nextOffer', 'bookings']);

        if (!empty($filters['status'])) {
            $statuses = self::STATUS_GROUPS[$filters['status']] ?? (array) $filters['status'];
            $query->whereIn('status', $statuses);
        }

        return $query->latest()->paginate((int) ($filters['per_page'] ?? 15));
    }

    public function checkout(Actor|Customer $actor, array $data): Order
    {
        $actor = $actor instanceof Customer ? new Actor($actor, null) : $actor;
        $customer = $actor->customer;

        return DB::transaction(function () use ($actor, $customer, $data) {
            $cart = $this->cartService->show($actor);
            if ($cart->items->isEmpty()) {
                throw ApiException::badRequest(__('messages.cart_empty'));
            }

            $type = $data['type']; // basra | delivery
            $branch = null;
            $governorate = null;
            $shippingFee = 0;
            $installationFee = 0;

            if ($type === Order::TYPE_BASRA) {
                $branch = Branch::findOrFail($data['branch_id']);
            } else {
                $governorate = Governorate::findOrFail($data['governorate_id']);
                if ($governorate->is_basra) {
                    throw ApiException::badRequest(__('messages.basra_use_branch'));
                }
                $shippingFee = (float) $governorate->shipping_fee;
            }

            $subtotal = 0;
            $tires = 0;
            $itemsData = [];

            foreach ($cart->items as $item) {
                $product = Product::lockForUpdate()->find($item->product_id);
                if (!$product || !$product->is_sellable) {
                    throw ApiException::badRequest(__('messages.product_unavailable'));
                }
                if ($product->stock < $item->quantity) {
                    throw ApiException::badRequest(__('messages.insufficient_stock'));
                }
                $price = (float) $product->effective_price;
                $line = round($price * $item->quantity, 2);
                $subtotal += $line;
                $tires += $product->type === Product::TYPE_TIRE ? $item->quantity : 0;

                $itemsData[] = [
                    'product_id' => $product->id,
                    'product_name' => $product->name,
                    'product_sku' => $product->sku,
                    'quantity' => $item->quantity,
                    'unit_price' => $price,
                    'total' => $line,
                ];

                $product->decrement('stock', $item->quantity);
                $product->increment('real_sales_count', $item->quantity);
            }

            // fitting at the branch is charged per tyre and free for a full set; never accepted from the client, never with shipping
            if ($type === Order::TYPE_BASRA && $tires > 0 && $tires < 4) {
                $installationFee = $tires * (float) Setting::getValue('checkout', 'installation_fee_per_tire', 5000);
            }

            $phone = $data['customer_phone'] ?? $customer?->phone;
            $discount = 0.0;
            $offerId = null;
            if (!empty($data['offer_code'])) {
                $applied = $this->cartService->computeOffer(
                    $data['offer_code'],
                    array_column($itemsData, 'total', 'product_id'),
                    $customer?->id,
                    // pickup in Basra has no governorate on the order, but Basra-only offers must still match it
                    $governorate?->id ?? Governorate::where('is_basra', true)->value('id'),
                    actor: $actor,
                    phone: $phone,
                );
                $discount = (float) $applied['discount'];
                $offerId = $applied['offer']->id;
                // atomic usage count (guarded by usage_limit so concurrent checkouts can't oversell a coupon)
                $consumed = Offer::whereKey($offerId)
                    ->where(fn($q) => $q->whereNull('usage_limit')->orWhere('usage_limit', 0)->orWhereColumn('used_count', '<', 'usage_limit'))
                    ->increment('used_count');
                if (!$consumed) {
                    throw ApiException::badRequest(__('messages.offer_invalid'));
                }
            }
            $total = max(0, $subtotal - $discount + $shippingFee + $installationFee);
            if ($subtotal <= 0 || $total <= 0) {
                throw ApiException::badRequest(__('messages.product_unavailable'));
            }

            $installment = ($data['payment_method'] ?? null) === 'installment';
            $proofPath = null;
            if ($installment) {
                $cfg = InstallmentSettings::all();
                if (!$cfg['enabled'] || !in_array((int) ($data['installment_months'] ?? 0), $cfg['months'], true)) {
                    throw ApiException::badRequest(__('messages.installments_unavailable'));
                }
                $down = (float) ($data['down_payment'] ?? 0);
                if ($down < $total * $cfg['min_down_percent'] / 100 || $down >= $total) {
                    throw ApiException::badRequest(__('messages.invalid_down_payment', ['percent' => $cfg['min_down_percent']]));
                }
                $proofPath = $data['payment_proof']->store('payment-proofs', 'public');
            }

            $order = Order::create([
                'reference' => $this->generateReference(),
                'customer_id' => $customer?->id,
                'is_guest' => $customer === null,
                'guest_token' => $customer === null ? $actor->guestToken : null,
                'customer_locale' => $data['locale'] ?? $customer?->locale ?? app()->getLocale(),
                'governorate_id' => $governorate?->id,
                'branch_id' => $branch?->id,
                'type' => $type,
                'status' => Order::STATUS_PENDING,
                'payment_method' => $data['payment_method'] ?? 'cod',
                'down_payment' => $installment ? $down : null,
                'installment_months' => $installment ? (int) $data['installment_months'] : null,
                'payment_proof' => $proofPath,
                'payment_status' => 'pending',
                'subtotal' => $subtotal,
                'discount' => $discount,
                'offer_id' => $offerId,
                'shipping_fee' => $shippingFee,
                'installation_fee' => $installationFee,
                'total' => $total,
                'customer_name' => $data['customer_name'] ?? $customer?->name,
                'customer_phone' => $phone,
                'customer_email' => $data['customer_email'] ?? $customer?->email,
                'shipping_address' => $data['shipping_address'] ?? null,
                'notes' => $data['notes'] ?? null,
                'placed_at' => now(),
            ]);

            $order->items()->createMany($itemsData);

            if ($type === Order::TYPE_BASRA && !empty($data['booking_at'])) {
                // same slot rules as a booking made on its own; a full or closed slot rolls the whole order back
                $this->bookingService->create($actor, [
                    'branch_id' => $branch->id,
                    'service_id' => Service::where('is_active', true)->orderByRaw("slug = 'tire-installation' desc")->orderBy('sort_order')->firstOrFail()->id,
                    'order_id' => $order->id,
                    'scheduled_at' => $data['booking_at'],
                    'customer_name' => $order->customer_name,
                    'customer_phone' => $order->customer_phone,
                    'customer_email' => $order->customer_email,
                    'locale' => $order->customer_locale,
                ]);
            }

            $order->update(['next_offer_id' => $this->issueNextOrderCoupon($order)->id]);

            if ($installment) {
                $months = (int) $data['installment_months'];
                $each = round(($total - $down) / $months); // whole dinars, as the checkout shows
                $rows = [['sequence' => 0, 'amount' => $down, 'due_date' => now()->toDateString()]];
                for ($i = 1; $i <= $months; $i++) {
                    $rows[] = [
                        'sequence' => $i,
                        // last installment absorbs rounding
                        'amount' => $i === $months ? round($total - $down - $each * ($months - 1), 2) : $each,
                        'due_date' => now()->addMonthsNoOverflow($i)->toDateString(),
                    ];
                }
                $order->installments()->createMany($rows);
            }

            OrderStatusLog::create([
                'order_id' => $order->id,
                'from_status' => null,
                'to_status' => Order::STATUS_PENDING,
                'note' => 'Order placed by customer',
                'actor_type' => $customer ? Customer::class : null,
                'actor_id' => $customer?->id,
            ]);

            $this->cartService->clear($actor);

            $driver = $installment ? 'bank_transfer' : ($data['payment_method'] ?? 'cod');
            $this->paymentService->initiate($order, $driver);

            OrderPlaced::dispatch($order);

            return $order->load('items.product.images', 'governorate', 'governorate.translations', 'branch', 'branch.translations', 'payments.gateway', 'nextOffer', 'bookings');
        });
    }

    public function cancel(Order $order, ?Customer $by = null): Order
    {
        if (!in_array($order->status, [Order::STATUS_PENDING, Order::STATUS_CONFIRMED], true)) {
            throw ApiException::badRequest(__('messages.cannot_cancel'));
        }
        return $this->changeStatus($order, Order::STATUS_CANCELLED, 'Cancelled', $by);
    }

    /** A cancelled order already gave its stock back, so it can only be refunded, never reopened. */
    public function allowedStatuses(string $from): array
    {
        return match ($from) {
            Order::STATUS_CANCELLED => [Order::STATUS_CANCELLED, Order::STATUS_REFUNDED],
            Order::STATUS_REFUNDED => [Order::STATUS_REFUNDED],
            default => Order::STATUSES,
        };
    }

    public function changeStatus(Order $order, string $status, ?string $note = null, mixed $actor = null): Order
    {
        return DB::transaction(function () use ($order, $status, $note, $actor) {
            // Locked read: two cancellations at once must not restore the stock twice.
            $from = Order::whereKey($order->id)->lockForUpdate()->value('status');
            if (!in_array($status, $this->allowedStatuses($from), true)) {
                throw ApiException::badRequest(__('messages.order_closed'));
            }
            $order->update(['status' => $status] + (
                !$order->delivered_at && in_array($status, [Order::STATUS_DELIVERED, Order::STATUS_COMPLETED], true) ? ['delivered_at' => now()] : []
            ));

            // Restore stock (and release the coupon use) if cancelled
            if ($status === Order::STATUS_CANCELLED && in_array($from, [Order::STATUS_PENDING, Order::STATUS_CONFIRMED, Order::STATUS_PROCESSING], true)) {
                if ($order->offer_id) {
                    Offer::whereKey($order->offer_id)->where('used_count', '>', 0)->decrement('used_count');
                }
                // the thank-you coupon is earned by an order that stands
                Offer::whereKey($order->next_offer_id)->where('used_count', 0)->update(['is_active' => false]);
                foreach ($order->items as $item) {
                    if ($item->product) {
                        $item->product->increment('stock', $item->quantity);
                        $item->product->decrement('real_sales_count', $item->quantity);
                    }
                }
            }

            OrderStatusLog::create([
                'order_id' => $order->id,
                'from_status' => $from,
                'to_status' => $status,
                'note' => $note,
                'actor_type' => $actor ? get_class($actor) : null,
                'actor_id' => $actor?->getKey(),
            ]);

            if ($from !== $status) {
                \App\Events\OrderStatusChanged::dispatch($order, $from);
            }

            return $order->fresh('items.product.images');
        });
    }

    /** Thank-you coupon: 5 % once within 30 days, for this customer (or this guest's phone) only. */
    protected function issueNextOrderCoupon(Order $order): Offer
    {
        do {
            $code = 'TM-' . strtoupper(Str::random(6));
        } while (Offer::where('code', $code)->exists());

        $offer = Offer::create([
            'code' => $code,
            'discount_type' => 'percent',
            'discount_value' => 5,
            'min_subtotal' => 0,
            'usage_limit' => 1,
            'starts_at' => now(),
            'ends_at' => now()->addDays(30),
            'is_active' => true,
            'phone' => $order->customer_id ? null : $order->phone_normalized,
            'ar' => ['title' => 'خصم 5% على طلبك القادم'],
            'en' => ['title' => '5% off your next order'],
        ]);
        if ($order->customer_id) {
            $offer->customers()->attach($order->customer_id);
        }

        return $offer;
    }

    protected function generateReference(): string
    {
        return 'ORD-' . now()->format('ymd') . '-' . strtoupper(Str::random(6));
    }
}
