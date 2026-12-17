<?php

namespace App\Services;

use App\Models\AutomationSetting;
use App\Models\Cart;
use App\Models\CartAbandonment;
use App\Models\Order;
use App\Models\WhatsappLog;
use App\Models\WhatsappTemplate;
use App\Support\NotificationSettings;
use App\Support\WhatsappSettings;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Builder;

/** Delayed WhatsApp messages: after-sale follow-ups (by delivery date) and abandoned-cart reminders. */
class FollowUpService
{
    /** A message missed because the server was down is still sent this many days late, never later. */
    public const GRACE_DAYS = 7;

    public function __construct(private readonly WhatsappService $whatsapp) {}

    public static function enabled(): bool
    {
        return (bool) WhatsappSettings::get('followups_enabled') && NotificationSettings::whatsappEnabled();
    }

    /** Delivered orders a follow-up template is due for between two moments. */
    public function dueOrders(WhatsappTemplate $template, CarbonInterface $from, CarbonInterface $to): Builder
    {
        $days = (int) $template->trigger_after_days;

        return Order::query()
            ->whereIn('status', [Order::STATUS_DELIVERED, Order::STATUS_COMPLETED]) // cancelled, refunded and unreceived orders never match
            ->whereBetween('delivered_at', [$from->copy()->subDays($days), $to->copy()->subDays($days)])
            ->when($template->order_type, fn ($q, $type) => $q->where('type', $type))
            ->when($template->product_type, fn ($q, $type) => $q->whereHas('items.product', fn ($p) => $p->where('type', $type)))
            ->when(WhatsappSettings::get('followups_since'), fn ($q, $since) => $q->where('delivered_at', '>=', $since))
            ->whereDoesntHave('whatsappLogs', fn ($q) => $q->where('whatsapp_template_id', $template->id));
    }

    /** @return int messages handed to WhatsApp */
    public function sendDue(): int
    {
        if (!self::enabled()) {
            return 0;
        }

        $sent = 0;
        foreach (WhatsappTemplate::followUps()->where('is_active', true)->get() as $template) {
            $this->dueOrders($template, now()->subDays(self::GRACE_DAYS), now())->with('items.product.translations')
                ->chunkById(100, function ($orders) use ($template, &$sent) {
                    foreach ($orders as $order) {
                        if ($this->blocked($order->customer_phone, $template)) {
                            continue;
                        }
                        $sent += $this->whatsapp->send($order->customer_phone, $template->key, [], $order->customer_locale ?: 'ar', $order) ? 1 : 0;
                    }
                });
        }

        return $sent;
    }

    /** shortcut: only signed-in customers are reminded, a guest cart has no phone number until checkout */
    public function sendAbandonedCarts(): int
    {
        $template = WhatsappTemplate::where('key', WhatsappTemplate::CART_ABANDONMENT)->where('is_active', true)->first();
        if (!self::enabled() || !$template) {
            return 0;
        }
        $days = max(1, (int) $template->trigger_after_days);

        $sent = 0;
        Cart::whereNotNull('customer_id')
            ->whereHas('items')
            ->whereDoesntHave('items', fn ($q) => $q->where('updated_at', '>', now()->subDays($days)))
            ->whereHas('items', fn ($q) => $q->where('updated_at', '>=', now()->subDays($days + self::GRACE_DAYS)))
            ->with(['customer', 'items'])
            ->chunkById(100, function ($carts) use ($template, &$sent) {
                foreach ($carts as $cart) {
                    $phone = $cart->customer?->phone;
                    $reminded = CartAbandonment::where('cart_id', $cart->id)->where('reminder_sent_at', '>=', $cart->items->max('updated_at'))->exists();
                    if (!$phone || $reminded || $this->blocked($phone, $template)) {
                        continue;
                    }
                    $log = $this->whatsapp->send($phone, $template->key, [
                        'customer_name' => $cart->customer->name,
                        'cart_total' => number_format((float) $cart->items->sum(fn ($i) => $i->unit_price * $i->quantity)),
                        'cart_url' => config('app.frontend_url') . '/cart',
                    ], $cart->customer->locale ?: 'ar', $cart);
                    if ($log) {
                        CartAbandonment::create(['cart_id' => $cart->id, 'reminder_sent_at' => now()]);
                        $sent++;
                    }
                }
            });

        return $sent;
    }

    /** Opted out, or the same phone already got this message this week (two orders delivered together). */
    private function blocked(string $phone, WhatsappTemplate $template): bool
    {
        return AutomationSetting::isDisabledFor($phone)
            || WhatsappLog::where('whatsapp_template_id', $template->id)
                ->where('phone', \App\Support\Phone::normalize($phone) ?: $phone)
                ->where('created_at', '>=', now()->subDays(self::GRACE_DAYS))->exists();
    }
}
