<?php

namespace App\Models;

use App\Services\InstallmentSettings;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class OrderInstallment extends Model
{
    protected $fillable = ['order_id', 'sequence', 'amount', 'due_date', 'status', 'paid_at', 'paid_note'];

    protected $casts = ['amount' => 'decimal:2', 'due_date' => 'date', 'paid_at' => 'datetime'];

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    /** Unpaid and past due date + grace days. */
    public function scopeLate(Builder $q): Builder
    {
        return $q->where('status', 'pending')
            ->whereDate('due_date', '<', now()->subDays(InstallmentSettings::graceDays())->toDateString());
    }

    /** paid | late | due_soon (within 7 days) | pending */
    public function getDisplayStatusAttribute(): string
    {
        if ($this->status === 'paid') {
            return 'paid';
        }
        $limit = now()->subDays(InstallmentSettings::graceDays())->startOfDay();
        if ($this->due_date->lt($limit)) {
            return 'late';
        }
        return $this->due_date->lte(now()->addDays(7)) ? 'due_soon' : 'pending';
    }
}
