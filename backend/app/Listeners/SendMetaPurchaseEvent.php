<?php

namespace App\Listeners;

use App\Events\OrderPlaced;
use App\Models\Setting;
use Illuminate\Support\Facades\Http;

/** Meta Conversions API: server-side Purchase event (needs meta_pixel_id + meta_capi_token in admin → Settings). */
class SendMetaPurchaseEvent
{
    public function handle(OrderPlaced $e): void
    {
        $pixel = Setting::getValue('tracking', 'meta_pixel_id');
        $token = Setting::getValue('tracking', 'meta_capi_token');
        if (! $pixel || ! $token) {
            return;
        }
        $o = $e->order;
        $hash = fn (?string $v) => $v ? hash('sha256', mb_strtolower(trim($v))) : null;
        try {
            $res = Http::timeout(3)->post("https://graph.facebook.com/v19.0/{$pixel}/events?access_token={$token}", ['data' => [[
                'event_name' => 'Purchase',
                'event_time' => now()->timestamp,
                'event_id' => 'order-' . $o->id, // lets Meta dedupe against the browser pixel
                'action_source' => 'website',
                'user_data' => array_filter(['ph' => $hash(preg_replace('/\D/', '', (string) $o->customer_phone)), 'em' => $hash($o->customer_email)]),
                'custom_data' => ['currency' => 'IQD', 'value' => (float) $o->total],
            ]]]);
            if ($res->failed()) {
                \Illuminate\Support\Facades\Log::warning('Meta CAPI rejected Purchase event', ['order_id' => $o->id, 'status' => $res->status(), 'body' => mb_substr($res->body(), 0, 300)]);
            }
        } catch (\Throwable $ex) {
            report($ex); // tracking must never break checkout
        }
    }
}
