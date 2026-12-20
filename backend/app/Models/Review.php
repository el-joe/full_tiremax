<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Review extends Model
{
    public const TYPE_CUSTOMER = 'customer';
    public const TYPE_EXPERT = 'expert';

    public const KINDS = ['text', 'chat', 'photo', 'video'];

    protected $fillable = [
        'customer_id',
        'product_id',
        'order_id',
        'type',
        'rating',
        'comment',
        'is_approved',
        'author_name',
        'kind',
        'media',
        'poster',
    ];

    protected $casts = [
        'is_approved' => 'boolean',
    ];

    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }
}
