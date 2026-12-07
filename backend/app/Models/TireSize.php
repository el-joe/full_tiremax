<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** A full tire size (width/aspect ratio R rim) that vehicles can be linked to. */
class TireSize extends Model
{
    protected $fillable = ['width', 'aspect_ratio', 'rim_diameter', 'is_active'];

    protected $casts = ['is_active' => 'boolean'];

    public function getLabelAttribute(): string
    {
        return "{$this->width}/{$this->aspect_ratio} R{$this->rim_diameter}";
    }
}
