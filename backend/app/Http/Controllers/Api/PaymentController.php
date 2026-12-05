<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Services\PaymentService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PaymentController extends Controller
{
    public function __construct(protected PaymentService $paymentService) {}

    public function gateways(): JsonResponse
    {
        // bank account details are meant for customers (transfer / down payment instructions)
        $data = $this->paymentService->activeGateways()->map(function ($g) {
            $row = $g->toArray();
            if ($g->driver === 'bank_transfer') {
                $row['bank_details'] = collect(\App\Models\PaymentGateway::find($g->id)?->credentials ?? [])->only(['bank_name', 'account_name', 'account_number', 'iban', 'swift'])->all();
            }
            return $row;
        });

        return response()->json(['data' => $data, 'installments' => \App\Services\InstallmentSettings::all()]);
    }

    public function show(Request $request, Order $order): JsonResponse
    {
        $this->authorizeOrder($request, $order);

        $payment = $this->paymentService->getForOrder($order);

        if (!$payment) {
            return response()->json(['message' => 'No payment found for this order.'], 404);
        }

        return response()->json(['data' => $payment->load('gateway:id,name,display_name,driver')]);
    }

    public function paymobCallback(Request $request): JsonResponse
    {
        $payload = $request->all();

        $result = $this->paymentService->handleCallback('paymob', $payload);

        return response()->json(['status' => $result->status]);
    }

    private function authorizeOrder(Request $request, Order $order): void
    {
        if (!\App\Support\Actor::fromRequest($request)->owns($order)) {
            abort(403);
        }
    }
}
