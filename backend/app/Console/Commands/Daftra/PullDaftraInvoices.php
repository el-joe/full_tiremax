<?php

namespace App\Console\Commands\Daftra;

use App\Integrations\Daftra;
use App\Services\DaftraOrderSyncService;
use App\Support\AdminAlert;
use Illuminate\Console\Command;

class PullDaftraInvoices extends Command
{
    protected $signature = 'daftra:pull-invoices {--days=7 : How far back to look}';
    protected $description = 'Update payment status from Daftra and import invoices created directly in it';

    public function handle(): int
    {
        if (!Daftra::isActive()) {
            $this->error(__('messages.admin.daftra_disabled'));

            return self::FAILURE;
        }
        try {
            $done = app(DaftraOrderSyncService::class)->pullInvoices((int) $this->option('days'));
        } catch (\Throwable $e) {
            AdminAlert::send('daftra_pull_failed', 'daftra_logs.view', url: route('admin.daftra-logs.index'), everyMinutes: 1440);
            $this->error($e->getMessage());

            return self::FAILURE;
        }
        $this->info("{$done['imported']} imported, {$done['updated']} updated.");

        return self::SUCCESS;
    }
}
