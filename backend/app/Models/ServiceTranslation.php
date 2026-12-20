<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ServiceTranslation extends Model
{
    public $timestamps = false;
    protected $fillable = ['name', 'description', 'long_description', 'faqs'];
    protected $casts = ['faqs' => 'array'];
}
