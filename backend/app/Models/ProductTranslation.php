<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ProductTranslation extends Model
{
    public $timestamps = false;
    protected $fillable = [
        'name',
        'short_description',
        'description',
        'pattern_name',
        'usage_notes',
        'promo_red',
        'promo_yellow',
        'meta_title',
        'meta_description',
        'product_id',
        'locale',
    ];
}
