<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Cart extends Model
{
    protected $fillable = ['customer_id', 'session_id', 'governorate_id', 'guest_token', 'reminder_consent', 'reminder_phone', 'reminder_locale'];
    protected $casts = ['reminder_consent' => 'boolean'];

    /** Signed token for the reminder link (see Order::publicToken). */
    public function restoreToken(): string
    {
        return substr(hash_hmac('sha256', 'cart|' . $this->id . '|' . $this->created_at?->timestamp, (string) config('app.key')), 0, 32);
    }

    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    public function governorate(): BelongsTo
    {
        return $this->belongsTo(Governorate::class);
    }

    public function items(): HasMany
    {
        return $this->hasMany(CartItem::class);
    }
}
