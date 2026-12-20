<?php

namespace App\Console\Commands;

use App\Services\FollowUpService;
use Illuminate\Console\Command;

class SendProductAlerts extends Command
{
    protected $signature = 'whatsapp:product-alerts';
    protected $description = 'Send back-in-stock and price-drop alerts by WhatsApp (one message per subscription)';

    public function handle(FollowUpService $followUps): int
    {
        $this->info("{$followUps->sendProductAlerts()} product alert(s).");

        return self::SUCCESS;
    }
}
