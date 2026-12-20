<?php

use App\Integrations\Daftra;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Schedule::command('daftra:sync-products')->everyThirtyMinutes()->when(fn () => Daftra::isActive());
// catch-up for orders placed while Daftra was off (or whose push failed)
Schedule::command('daftra:push-orders')->everyTenMinutes()->withoutOverlapping()->when(fn () => Daftra::isActive());
Schedule::command('daftra:pull-invoices')->hourly()->withoutOverlapping()->when(fn () => Daftra::isActive());
Schedule::command('customers:offer-alerts')->dailyAt('10:00')->timezone('Asia/Baghdad')->withoutOverlapping();
Schedule::command('bookings:send-reminders')->dailyAt('09:00');
Schedule::command('whatsapp:order-notifications')->everyFiveMinutes();
// daytime in Iraq, never at night
Schedule::command('whatsapp:follow-ups')->dailyAt('11:00')->timezone('Asia/Baghdad')->withoutOverlapping();
Schedule::command('whatsapp:product-alerts')->dailyAt('11:30')->timezone('Asia/Baghdad')->withoutOverlapping();
Schedule::command('whatsapp:flush-queued')->everyFiveMinutes()->withoutOverlapping();
Schedule::call(fn () => \App\Models\Cart::whereNull('customer_id')->whereNotNull('guest_token')->where('updated_at', '<', now()->subDays(30))->delete())->daily()->name('prune-guest-carts');
