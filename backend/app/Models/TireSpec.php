<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TireSpec extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'product_id',
        'width',
        'aspect_ratio',
        'rim_diameter',
        'load_index',
        'speed_rating',
        'usage_type',
        'runflat',
        'noise_db',
        'weight_kg',
    ];

    protected $casts = ['runflat' => 'boolean'];

    protected static function booted(): void
    {
        // one gate for the admin form, the import and Daftra: "91H" / "220" never reach the storefront again
        static::saving(function (self $spec) {
            $spec->load_index = self::cleanLoadIndex($spec->load_index);
            $spec->speed_rating = self::cleanSpeedRating($spec->speed_rating);
        });
    }

    /** "91H" → "91"; anything without a 2-3 digit index → null. */
    public static function cleanLoadIndex(mixed $value): ?string
    {
        return preg_match('/^\s*(\d{2,3})/', (string) $value, $m) ? $m[1] : null;
    }

    /** A speed rating is a letter symbol (H, V, ZR); a speed in km/h is not one. */
    public static function cleanSpeedRating(mixed $value): ?string
    {
        $value = strtoupper(trim((string) $value));

        return preg_match('/^[A-Z]{1,2}$/', $value) ? $value : null;
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    public function getSizeStringAttribute(): string
    {
        return "{$this->width}/{$this->aspect_ratio} R{$this->rim_diameter}";
    }
}
