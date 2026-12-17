<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AutomationSetting extends Model
{
    protected $fillable = ['customer_id', 'phone', 'is_disabled'];
    protected $casts = ['is_disabled' => 'boolean'];

    public static function isDisabledFor(?string $phone): bool
    {
        return static::where('phone', \App\Support\Phone::normalize((string) $phone) ?: $phone)->where('is_disabled', true)->exists();
    }

    public static function toggleFor(string $phone, ?int $customerId = null): bool
    {
        $row = static::firstOrNew(['phone' => \App\Support\Phone::normalize($phone) ?: $phone]);
        $row->fill(['is_disabled' => !$row->is_disabled, 'customer_id' => $row->customer_id ?? $customerId])->save();

        return $row->is_disabled;
    }
}
