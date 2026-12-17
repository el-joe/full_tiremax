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
                $row['bank_details'] = \App\Models\PaymentGateway::bankDetails();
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

        // a decimal cast is sent as a string, which the app cannot read as a number
        return response()->json(['data' => ['amount' => (float) $payment->amount] + $payment->load('gateway:id,name,display_name,driver')->toArray()]);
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
