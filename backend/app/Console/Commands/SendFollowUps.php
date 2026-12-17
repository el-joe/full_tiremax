<?php

namespace App\Console\Commands;

use App\Services\FollowUpService;
use Illuminate\Console\Command;

class SendFollowUps extends Command
{
    protected $signature = 'whatsapp:follow-ups';
    protected $description = 'Send due after-sale follow-ups and abandoned-cart reminders by WhatsApp';

    public function handle(FollowUpService $followUps): int
    {
        $this->info("{$followUps->sendDue()} follow-up(s), {$followUps->sendAbandonedCarts()} cart reminder(s).");

        return self::SUCCESS;
    }
}
