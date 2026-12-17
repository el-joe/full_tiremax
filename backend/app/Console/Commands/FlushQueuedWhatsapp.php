<?php

namespace App\Console\Commands;

use App\Services\WhatsappService;
use Illuminate\Console\Command;

class FlushQueuedWhatsapp extends Command
{
    protected $signature = 'whatsapp:flush-queued';
    protected $description = 'Send WhatsApp messages parked because of the QR sending limit or a disconnected session';

    public function handle(WhatsappService $whatsapp): int
    {
        if (!app(\App\Services\WhatsappGateway::class)->isConnected() && \App\Models\WhatsappLog::where('status', 'queued')->exists()) {
            \App\Support\AdminAlert::send('whatsapp_down', 'whatsapp.view', url: route('admin.whatsapp-connection.index'), everyMinutes: 720);
        }
        $this->info($whatsapp->flushQueued() . ' queued message(s) sent.');

        return self::SUCCESS;
    }
}
