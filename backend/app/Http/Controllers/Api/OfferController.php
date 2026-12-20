<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Cart;
use App\Models\Offer;
use App\Models\Setting;
use App\Services\CartService;
use App\Support\Actor;
use App\Support\ApiResponse;
use Illuminate\Http\Request;

class OfferController extends Controller
{
    /** The first-order offer of the top bar; `eligible` is false once this customer / guest has an order. */
    public function welcome(Request $request, CartService $carts)
    {
        $code = (string) Setting::getValue('checkout', 'welcome_offer_code');
        $offer = $code !== '' ? Offer::where('code', $code)->first() : null;
        if (!$offer?->isLive()) {
            return response()->json(['success' => true, 'data' => null]); // ApiResponse drops a null `data`
        }

        $actor = Actor::fromRequest($request);
        $phone = !$actor->customer && $actor->guestToken ? Cart::where('guest_token', $actor->guestToken)->value('reminder_phone') : null;

        return ApiResponse::success([
            'code' => $offer->code,
            'title' => $offer->title,
            'discount_percent' => $offer->discount_type === 'percent' ? (float) $offer->discount_value : null,
            'eligible' => !$offer->first_order_only || $carts->isFirstOrder($actor, $phone),
        ]);
    }
}
