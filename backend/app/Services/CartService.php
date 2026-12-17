<?php

namespace App\Services;

use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Customer;
use App\Support\Actor;
use App\Models\Offer;
use App\Models\Product;
use App\Support\ApiException;
use Illuminate\Support\Facades\DB;

class CartService
{
    public function getOrCreate(Actor|Customer $actor): Cart
    {
        $actor = $actor instanceof Customer ? new Actor($actor, null) : $actor;
        if ($actor->customer) {
            return Cart::firstOrCreate(['customer_id' => $actor->customer->id]);
        }
        if (!$actor->guestToken) {
            throw ApiException::unauthorized(__('messages.unauthenticated'));
        }
        return Cart::firstOrCreate(['guest_token' => $actor->guestToken]);
    }

    public function show(Actor|Customer $customer): Cart
    {
        $cart = $this->getOrCreate($customer);
        $cart->load(['items.product.brand.translations', 'items.product.images', 'items.product.activeFlashSale', 'governorate.translations']);

        // prices move after an item is added (flash sale starts/ends, admin edits): show what checkout will charge
        foreach ($cart->items as $item) {
            if ($item->product && (float) $item->unit_price !== $item->product->effective_price) {
                $item->update(['unit_price' => $item->product->effective_price]);
            }
        }

        return $cart;
    }

    public function addItem(Actor|Customer $customer, int $productId, int $quantity = 1): Cart
    {
        return DB::transaction(function () use ($customer, $productId, $quantity) {
            $cart = $this->getOrCreate($customer);
            $product = Product::active()->findOrFail($productId);

            $item = CartItem::firstOrNew([
                'cart_id' => $cart->id,
                'product_id' => $product->id,
            ]);
            $newQuantity = ($item->exists ? $item->quantity : 0) + $quantity;

            if ($product->stock < $newQuantity) {
                throw ApiException::badRequest(__('messages.insufficient_stock'));
            }

            $item->quantity = $newQuantity;
            $item->unit_price = $product->effective_price;
            $item->save();

            return $this->show($customer);
        });
    }

    public function updateItem(Actor|Customer $customer, int $itemId, int $quantity): Cart
    {
        return DB::transaction(function () use ($customer, $itemId, $quantity) {
            $cart = $this->getOrCreate($customer);
            $item = $cart->items()->where('id', $itemId)->firstOrFail();

            if ($quantity <= 0) {
                $item->delete();
            } else {
                if ($item->product->stock < $quantity) {
                    throw ApiException::badRequest(__('messages.insufficient_stock'));
                }
                $item->update(['quantity' => $quantity]);
            }

            return $this->show($customer);
        });
    }

    public function removeItem(Actor|Customer $customer, int $itemId): Cart
    {
        $cart = $this->getOrCreate($customer);
        $cart->items()->where('id', $itemId)->delete();
        return $this->show($customer);
    }

    public function clear(Actor|Customer $customer): void
    {
        $cart = $this->getOrCreate($customer);
        $cart->items()->delete();
    }

    /** Cart preview of a coupon. The governorate is optional here; checkout always enforces it. */
    public function applyOffer(Actor|Customer $customer, string $code, ?int $governorateId = null): array
    {
        $cart = $this->show($customer);
        $lines = $cart->items->mapWithKeys(fn ($i) => [$i->product_id => $i->unit_price * $i->quantity])->all();

        return $this->computeOffer($code, $lines, $cart->customer_id, $governorateId ?? $cart->governorate_id, strictGovernorate: false);
    }

    /**
     * Server-side discount computation (never trust client amounts).
     *
     * @param array<int, float> $lines product id => line total
     */
    public function computeOffer(string $code, array $lines, ?int $customerId, ?int $governorateId, bool $strictGovernorate = true): array
    {
        $offer = Offer::with(['products:id', 'governorates:id', 'customers:id'])->where('code', $code)->firstOrFail();
        if (!$offer->isLive()) {
            throw ApiException::badRequest(__('messages.offer_invalid'));
        }

        // an empty target list means "everyone / everything"
        if ($offer->customers->isNotEmpty() && !$offer->customers->contains('id', $customerId)) {
            throw ApiException::badRequest(__('messages.offer_not_for_you'));
        }
        if ($offer->governorates->isNotEmpty() && ($governorateId || $strictGovernorate)
            && !$offer->governorates->contains('id', $governorateId)) {
            throw ApiException::badRequest(__('messages.offer_not_in_governorate'));
        }

        $subtotal = (float) array_sum($lines);
        $eligible = $offer->products->isEmpty()
            ? $subtotal
            : (float) array_sum(array_intersect_key($lines, $offer->products->keyBy('id')->all()));
        if ($eligible <= 0) {
            throw ApiException::badRequest(__('messages.offer_not_for_products'));
        }

        if ($subtotal < (float) $offer->min_subtotal) {
            throw ApiException::badRequest(__('messages.offer_min_subtotal'));
        }

        $discount = $offer->discount_type === 'percent'
            ? round($eligible * ($offer->discount_value / 100), 2)
            : (float) $offer->discount_value;
        $discount = min($discount, $eligible);

        return [
            'offer' => $offer,
            'discount' => $discount,
            'subtotal' => $subtotal,
            'total' => max(0, $subtotal - $discount),
        ];
    }
}
