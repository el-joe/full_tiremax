<?php

namespace App\Services;

use App\Models\Setting;

/** Global installment configuration (admin → Settings → Installments). Applies to product orders only. */
class InstallmentSettings
{
    public static function all(): array
    {
        $rows = Setting::where('group', 'installments')->get()->keyBy('key');
        $v = fn (string $k, $d) => $rows->get($k)?->getTypedValue() ?? $d;

        $months = collect(explode(',', (string) $v('installments_months', '3,6,9,12')))
            ->map(fn ($m) => (int) trim($m))->filter(fn ($m) => $m >= 2 && $m <= 12)->unique()->sort()->values()->all();

        return [
            'enabled' => (bool) $v('installments_enabled', true) && $months !== [],
            'min_down_percent' => max(1, min(99, (int) $v('installments_min_down_percent', 30))),
            'months' => $months,
            'grace_days' => max(0, (int) $v('installments_grace_days', 0)),
        ];
    }

    public static function graceDays(): int
    {
        return self::all()['grace_days'];
    }
}
