<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** "Tell me when it is back / cheaper": one WhatsApp message, then the alert is closed. */
class ProductAlert extends Model
{
    public const TYPE_STOCK = 'stock';
    public const TYPE_PRICE = 'price';

    protected $fillable = ['product_id', 'type', 'customer_id', 'guest_token', 'phone', 'name', 'locale', 'price_at_subscription', 'closed_at'];

    protected $hidden = ['guest_token', 'phone'];

    protected $casts = ['price_at_subscription' => 'decimal:2', 'closed_at' => 'datetime'];

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    public function scopeOpen(Builder $q): Builder
    {
        return $q->whereNull('closed_at');
    }
}
