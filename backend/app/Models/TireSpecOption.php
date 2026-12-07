<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/** One allowed value of a tire specification, managed in admin (width, aspect ratio, rim, load index, speed rating). */
class TireSpecOption extends Model
{
    public const TYPES = ['width', 'aspect_ratio', 'rim_diameter', 'load_index', 'speed_rating'];

    protected $fillable = ['type', 'value', 'label', 'is_active', 'sort_order'];

    protected $casts = ['is_active' => 'boolean'];

    public function scopeOfType(Builder $q, string $type): Builder
    {
        return $q->where('type', $type);
    }

    /** Active values of a type in display order, e.g. ['205' => '205', 'V' => 'V — 240 km/h']. */
    public static function choices(string $type): array
    {
        return static::ofType($type)->where('is_active', true)->orderBy('sort_order')->orderBy('id')
            ->get(['value', 'label'])->mapWithKeys(fn ($o) => [$o->value => $o->label ?: $o->value])->all();
    }
}
