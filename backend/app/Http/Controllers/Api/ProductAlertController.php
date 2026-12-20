<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\ProductAlert;
use App\Support\Actor;
use App\Support\ApiException;
use App\Support\ApiResponse;
use App\Support\Phone;
use Illuminate\Http\Request;

class ProductAlertController extends Controller
{
    public function index(Request $request)
    {
        $alerts = $this->mine(Actor::fromRequest($request)->require())->latest('id')->get();

        return ApiResponse::success($alerts->map(fn ($a) => $this->present($a))->all());
    }

    public function store(Request $request)
    {
        $actor = Actor::fromRequest($request)->require();
        $data = $request->validate([
            'product_id' => ['required', 'integer', 'exists:products,id'],
            'type' => ['required', 'in:stock,price'],
            'phone' => [$actor->customer?->phone ? 'nullable' : 'required', 'string', 'max:20',
                fn ($attr, $value, $fail) => Phone::isValidIraqi($value) || $fail(__('messages.invalid_phone'))],
            'name' => ['nullable', 'string', 'max:120'],
            'locale' => ['nullable', 'in:en,ar'],
        ]);
        $product = Product::where('is_active', true)->findOrFail($data['product_id']);

        // one open alert per person, product and type: asking again updates it
        $alert = $this->mine($actor)->firstOrNew(['product_id' => $product->id, 'type' => $data['type']]);
        $alert->fill([
            'customer_id' => $actor->customer?->id,
            'guest_token' => $actor->customer ? null : $actor->guestToken,
            'phone' => Phone::normalize($data['phone'] ?? $actor->customer->phone),
            'name' => $data['name'] ?? $actor->customer?->name,
            'locale' => $data['locale'] ?? $actor->customer?->locale ?? app()->getLocale(),
            'price_at_subscription' => $product->effective_price,
        ])->save();

        return ApiResponse::created($this->present($alert), __('messages.alert_saved'));
    }

    public function destroy(Request $request, ProductAlert $alert)
    {
        if (!Actor::fromRequest($request)->require()->owns($alert)) {
            throw ApiException::notFound(); // same answer for "missing" and "not yours"
        }
        $alert->update(['closed_at' => $alert->closed_at ?? now()]);

        return ApiResponse::success(null, __('messages.deleted'));
    }

    private function mine(Actor $actor)
    {
        return ProductAlert::open()->where($actor->customer
            ? ['customer_id' => $actor->customer->id]
            : ['customer_id' => null, 'guest_token' => $actor->guestToken]);
    }

    /** Never the phone: the list is readable with a guest token alone. */
    private function present(ProductAlert $alert): array
    {
        return [
            'id' => $alert->id,
            'product_id' => $alert->product_id,
            'type' => $alert->type,
            'price_at_subscription' => (float) $alert->price_at_subscription,
            'created_at' => $alert->created_at?->toIso8601String(),
        ];
    }
}
