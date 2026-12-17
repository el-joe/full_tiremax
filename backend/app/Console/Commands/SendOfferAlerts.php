<?php

namespace App\Console\Commands;

use App\Models\Customer;
use App\Models\Favorite;
use App\Models\Offer;
use App\Notifications\CustomerOfferNotification;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Notification;

class SendOfferAlerts extends Command
{
    protected $signature = 'customers:offer-alerts';
    protected $description = 'In-site notices: favourites that got cheaper and offers that started';

    public function handle(): int
    {
        $drops = 0;
        Favorite::with(['product.translations', 'product.activeFlashSale'])->whereHas('product', fn ($q) => $q->where('is_active', true))
            ->chunkById(200, function ($favorites) use (&$drops) {
                $customers = Customer::whereKey($favorites->pluck('customer_id'))->where('is_active', true)->get()->keyBy('id');
                foreach ($favorites as $f) {
                    $price = (float) $f->product->effective_price;
                    if ($f->last_price !== null && $price < (float) $f->last_price && ($customer = $customers->get($f->customer_id))) {
                        $customer->notify(new CustomerOfferNotification('price_drop', collect(['ar', 'en'])->mapWithKeys(fn ($l) => [$l => [
                            'product' => $f->product->translate($l)?->name ?? $f->product->name, 'price' => number_format($price), 'old' => number_format((float) $f->last_price),
                        ]])->all(), ['product_id' => $f->product_id]));
                        $drops++;
                    }
                    if ($f->last_price === null || (float) $f->last_price !== $price) {
                        $f->update(['last_price' => $price]);
                    }
                }
            });

        $offers = 0;
        foreach (Offer::with('customers:id')->where('notify_customers', true)->whereNull('announced_at')->get() as $offer) {
            if (!$offer->isLive()) {
                continue;
            }
            $offer->update(['announced_at' => now()]); // before sending: a crash half way must not repeat the notice to everyone
            $notice = new CustomerOfferNotification('offer_available', collect(['ar', 'en'])->mapWithKeys(fn ($l) => [$l => [
                'title' => $offer->translate($l)?->title ?? $offer->title, 'code' => $offer->code,
            ]])->all());
            Customer::where('is_active', true)->when($offer->customers->isNotEmpty(), fn ($q) => $q->whereKey($offer->customers->modelKeys()))
                ->chunkById(200, fn ($customers) => Notification::sendNow($customers, $notice));
            $offers++;
        }
        $this->info("$drops price drop(s), $offers offer(s) announced.");

        return self::SUCCESS;
    }
}
