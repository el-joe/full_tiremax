<?php

namespace App\Services;

use App\Models\AutomationSetting;
use App\Models\Cart;
use App\Models\CartAbandonment;
use App\Models\Order;
use App\Models\ProductAlert;
use App\Models\WhatsappLog;
use App\Models\WhatsappTemplate;
use App\Support\NotificationSettings;
use App\Support\Phone;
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

    /** Customers' carts, and guest carts that agreed to a reminder and left a phone (PUT cart/reminder). */
    public function sendAbandonedCarts(): int
    {
        $template = WhatsappTemplate::where('key', WhatsappTemplate::CART_ABANDONMENT)->where('is_active', true)->first();
        if (!self::enabled() || !$template) {
            return 0;
        }
        $days = max(1, (int) $template->trigger_after_days);

        $sent = 0;
        Cart::where(fn ($q) => $q->whereNotNull('customer_id')
            ->orWhere(fn ($g) => $g->where('reminder_consent', true)->whereNotNull('reminder_phone')))
            ->whereHas('items')
            ->whereDoesntHave('items', fn ($q) => $q->where('updated_at', '>', now()->subDays($days)))
            ->whereHas('items', fn ($q) => $q->where('updated_at', '>=', now()->subDays($days + self::GRACE_DAYS)))
            ->with(['customer', 'items'])
            ->chunkById(100, function ($carts) use ($template, &$sent) {
                foreach ($carts as $cart) {
                    $phone = $cart->reminder_phone ?: $cart->customer?->phone;
                    $since = $cart->items->max('updated_at');
                    $reminded = CartAbandonment::where('cart_id', $cart->id)->where('reminder_sent_at', '>=', $since)->exists();
                    if (!$phone || $reminded || $this->orderedSince($cart, $phone, $since) || $this->blocked($phone, $template)) {
                        continue;
                    }
                    $locale = $cart->reminder_locale ?: $cart->customer?->locale ?: 'ar';
                    $log = $this->whatsapp->send($phone, $template->key, [
                        'customer_name' => $cart->customer?->name ?? __('messages.dear_customer', [], $locale),
                        'cart_total' => number_format((float) $cart->items->sum(fn ($i) => $i->unit_price * $i->quantity)),
                        // a guest may open the link on another device: the signed link copies the same items there
                        'cart_url' => config('app.frontend_url') . '/cart' . ($cart->customer_id ? '' : "?restore={$cart->id}&t={$cart->restoreToken()}"),
                    ], $locale, $cart);
                    if ($log) {
                        CartAbandonment::create(['cart_id' => $cart->id, 'reminder_sent_at' => now()]);
                        $sent++;
                    }
                }
            });

        return $sent;
    }

    /** Bought in the meantime (any status, even pending or from another device): a pending order is not an abandoned cart. */
    private function orderedSince(Cart $cart, string $phone, mixed $since): bool
    {
        return Order::where('created_at', '>=', $since)
            ->where(fn ($q) => $q->where('phone_normalized', Phone::normalize($phone))
                ->when($cart->customer_id, fn ($w, $id) => $w->orWhere('customer_id', $id))
                ->when($cart->guest_token, fn ($w, $t) => $w->orWhere('guest_token', $t)))
            ->exists();
    }

    /** Stock / price alerts: one message when the product is back or cheaper than at subscription, then closed. */
    public function sendProductAlerts(): int
    {
        if (!NotificationSettings::whatsappEnabled()) {
            return 0;
        }

        $sent = 0;
        ProductAlert::open()->with(['product.translations', 'product.activeFlashSale'])->chunkById(100, function ($alerts) use (&$sent) {
            foreach ($alerts as $alert) {
                $product = $alert->product;
                if (!$product?->is_sellable || $product->stock < 1) {
                    continue; // an alert only fires for something that can be bought now
                }
                $price = (float) $product->effective_price; // the selling price; a new crossed-out price alone changes nothing
                if ($alert->type === ProductAlert::TYPE_PRICE && $price >= (float) $alert->price_at_subscription) {
                    continue;
                }
                $alert->update(['closed_at' => now()]); // before sending: a crash half way must not message twice
                if (AutomationSetting::isDisabledFor($alert->phone)) {
                    continue;
                }
                $log = $this->whatsapp->send($alert->phone, $alert->type === ProductAlert::TYPE_PRICE ? WhatsappTemplate::PRODUCT_PRICE_DROP : WhatsappTemplate::PRODUCT_BACK_IN_STOCK, [
                    'customer_name' => $alert->name ?: __('messages.dear_customer', [], $alert->locale),
                    'product_name' => $product->translate($alert->locale)?->name ?? $product->name,
                    'price' => number_format($price),
                    'old_price' => number_format((float) $alert->price_at_subscription),
                    'product_url' => config('app.frontend_url') . '/store/' . $product->id,
                ], $alert->locale, $alert, force: true); // sent, queued and failed are all in the WhatsApp log with the reason
                $sent += $log ? 1 : 0;
            }
        });

        return $sent;
    }

    /** Opted out, or the same phone already got this message this week (two orders delivered together). */
    private function blocked(string $phone, WhatsappTemplate $template): bool
    {
        return AutomationSetting::isDisabledFor($phone)
            || WhatsappLog::where('whatsapp_template_id', $template->id)
                ->where('phone', Phone::normalize($phone) ?: $phone)
                ->where('created_at', '>=', now()->subDays(self::GRACE_DAYS))->exists();
    }
}
