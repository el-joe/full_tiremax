<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Astrotomic\Translatable\Contracts\Translatable as TranslatableContract;
use Astrotomic\Translatable\Translatable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Service extends Model implements TranslatableContract
{
    use \App\Models\Concerns\SearchesTranslations;
    use HasFactory, Translatable;

    protected $fillable = ['slug', 'icon', 'image', 'duration_minutes', 'price', 'is_active', 'sort_order', 'video', 'video_poster'];
    protected $casts = ['is_active' => 'boolean', 'price' => 'decimal:2'];

    protected $with = ['translations'];

    public array $translatedAttributes = ['name', 'description', 'long_description', 'faqs'];

    public function branches(): BelongsToMany
    {
        return $this->belongsToMany(Branch::class, 'branch_service')
            ->withPivot(['price_override', 'is_active']);
    }
}
