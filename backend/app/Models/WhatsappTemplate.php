<?php

namespace App\Models;

use Astrotomic\Translatable\Contracts\Translatable as TranslatableContract;
use Astrotomic\Translatable\Translatable;
use Illuminate\Database\Eloquent\Model;

class WhatsappTemplate extends Model implements TranslatableContract
{
    use Translatable;

    protected $fillable = ['key', 'trigger_after_days', 'is_active', 'variables', 'order_type', 'product_type'];

    protected $casts = [
        'is_active' => 'boolean',
        'variables' => 'array',
    ];

    protected $with = ['translations'];

    public array $translatedAttributes = ['subject', 'body'];

    public const CART_ABANDONMENT = 'cart_abandonment';
    public const PRODUCT_BACK_IN_STOCK = 'product_back_in_stock';
    public const PRODUCT_PRICE_DROP = 'product_price_drop';
    /** Keys created by the admin (extra offers); only these can be deleted. */
    public const CUSTOM_PREFIX = 'custom_';

    /** Delayed messages that count from the delivery date of an order. */
    public function scopeFollowUps(\Illuminate\Database\Eloquent\Builder $q): \Illuminate\Database\Eloquent\Builder
    {
        return $q->where('trigger_after_days', '>=', 1)->where('key', '!=', self::CART_ABANDONMENT);
    }
}
