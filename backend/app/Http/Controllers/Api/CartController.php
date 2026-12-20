<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreCartItemRequest;
use App\Http\Resources\CartResource;
use App\Models\Cart;
use App\Models\CartItem;
use App\Services\CartService;
use App\Support\Actor;
use App\Support\ApiException;
use App\Support\ApiResponse;
use App\Support\Phone;
use Illuminate\Http\Request;

class CartController extends Controller
{
    public function __construct(protected CartService $service)
    {
    }

    public function show(Request $request)
    {
        return ApiResponse::success(new CartResource($this->service->show(Actor::fromRequest($request)->require())));
    }

    public function addItem(StoreCartItemRequest $request)
    {
        $cart = $this->service->addItem(Actor::fromRequest($request)->require(), $request->product_id, (int) $request->quantity);
        return ApiResponse::success(new CartResource($cart), __('messages.added'));
    }

    public function updateItem(Request $request, CartItem $item)
    {
        $request->validate(['quantity' => ['required', 'integer', 'min:0', 'max:99']]);
        $cart = $this->service->updateItem(Actor::fromRequest($request)->require(), $item->id, (int) $request->quantity);
        return ApiResponse::success(new CartResource($cart), __('messages.updated'));
    }

    public function removeItem(Request $request, CartItem $item)
    {
        $cart = $this->service->removeItem(Actor::fromRequest($request)->require(), $item->id);
        return ApiResponse::success(new CartResource($cart), __('messages.deleted'));
    }

    public function clear(Request $request)
    {
        $this->service->clear(Actor::fromRequest($request)->require());
        return ApiResponse::success(null, __('messages.deleted'));
    }

    public function reminder(Request $request)
    {
        $data = $request->validate([
            'consent' => ['required', 'boolean'],
            'phone' => ['nullable', 'string', 'max:20', fn ($attr, $value, $fail) => Phone::isValidIraqi($value) || $fail(__('messages.invalid_phone'))],
            'locale' => ['nullable', 'in:en,ar'],
        ]);
        $cart = $this->service->setReminder(Actor::fromRequest($request)->require(), (bool) $data['consent'], $data['phone'] ?? null, $data['locale'] ?? null);

        return ApiResponse::success(new CartResource($cart), __('messages.updated'));
    }

    /** Link of the WhatsApp reminder: the signed token only lets the holder copy that cart's items. */
    public function restore(Request $request)
    {
        $data = $request->validate(['cart_id' => ['required', 'integer'], 'token' => ['required', 'string', 'max:64']]);
        $source = Cart::find($data['cart_id']);
        if (!$source || !hash_equals($source->restoreToken(), $data['token'])) {
            throw ApiException::notFound();
        }

        return ApiResponse::success(new CartResource($this->service->restore(Actor::fromRequest($request)->require(), $source)));
    }

    public function applyOffer(Request $request)
    {
        $request->validate(['code' => ['required', 'string'], 'governorate_id' => ['nullable', 'integer']]);
        $result = $this->service->applyOffer(Actor::fromRequest($request)->require(), $request->code, $request->integer('governorate_id') ?: null);
        return ApiResponse::success([
            'discount' => $result['discount'],
            'subtotal' => $result['subtotal'],
            'total' => $result['total'],
            'discount_percent' => $result['subtotal'] > 0
                ? round($result['discount'] / $result['subtotal'] * 100, 2)
                : 0,
            'offer' => [
                'code' => $result['offer']->code,
                'title' => $result['offer']->title,
                'discount_type' => $result['offer']->discount_type,
                'discount_value' => (float) $result['offer']->discount_value,
            ],
        ]);
    }
}
