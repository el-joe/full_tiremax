<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Review;
use App\Support\ApiException;
use App\Support\ApiResponse;
use Illuminate\Http\Request;

/** Reviews opened from the WhatsApp link: the signed token stands in for an account, so guests can review too. */
class OrderReviewController extends Controller
{
    public function show(Request $request, string $reference)
    {
        $order = Order::findByPublicToken($reference, (string) $request->query('t'));
        $order->load(['items.product.images', 'items.product.translations']);
        $reviewed = Review::where('order_id', $order->id)->pluck('product_id')->all();

        return ApiResponse::success([
            'reference' => $order->reference,
            'can_review' => $this->delivered($order),
            'items' => $order->items->whereNotNull('product_id')->unique('product_id')->values()->map(fn ($i) => [
                'product_id' => $i->product_id,
                'name' => $i->product?->name ?? $i->product_name,
                'image' => ($img = $i->product?->images->first()) ? asset('storage/' . $img->path) : null,
                'reviewed' => in_array($i->product_id, $reviewed, true),
            ]),
        ]);
    }

    public function store(Request $request, string $reference)
    {
        $order = Order::findByPublicToken($reference, (string) $request->input('t'));
        $data = $request->validate([
            'product_id' => ['required', 'integer'],
            'rating' => ['required', 'integer', 'between:1,5'],
            'comment' => ['nullable', 'string', 'max:1000'],
        ]);

        if (!$this->delivered($order)) {
            throw ApiException::badRequest(__('messages.review_order_not_delivered'));
        }
        if (!$order->items()->where('product_id', $data['product_id'])->exists()) {
            throw ApiException::badRequest(__('messages.review_product_not_in_order'));
        }
        if (Review::where('order_id', $order->id)->where('product_id', $data['product_id'])->exists()) {
            throw ApiException::badRequest(__('messages.review_already_submitted'));
        }

        Review::create($data + [
            'customer_id' => $order->customer_id,
            'author_name' => $order->customer_name,
            'order_id' => $order->id,
            'type' => Review::TYPE_CUSTOMER,
            'is_approved' => null, // pending moderation
        ]);

        return ApiResponse::created(null, __('messages.review_submitted'));
    }

    private function delivered(Order $order): bool
    {
        return in_array($order->status, [Order::STATUS_DELIVERED, Order::STATUS_COMPLETED], true);
    }
}
