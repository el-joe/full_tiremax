<?php

namespace App\Support;

use App\Models\Admin;
use App\Notifications\AdminAlertNotification;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Notification;

/** Bell alerts for the admins allowed to see the thing the alert is about. Wording: messages.admin.alerts.types.<type>. */
class AdminAlert
{
    /** @param int $everyMinutes repeats of the same alert inside this window are dropped (a broken integration fails every few minutes) */
    public static function send(string $type, string $permission, array $params = [], ?string $url = null, int $everyMinutes = 0): void
    {
        try {
            if ($everyMinutes && !Cache::add("admin-alert:$type:" . md5(json_encode($params['once'] ?? '')), 1, $everyMinutes * 60)) {
                return;
            }
            $admins = Admin::where('is_active', true)->get()->filter(fn (Admin $a) => $a->can($permission));
            Notification::sendNow($admins, new AdminAlertNotification($type, $params, $url));
        } catch (\Throwable $e) {
            // an alert must never break the order or booking it reports
            Log::error('Admin alert failed', ['type' => $type, 'error' => $e->getMessage()]);
        }
    }
}
