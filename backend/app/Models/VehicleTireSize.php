<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class VehicleTireSize extends Model
{
    public $timestamps = false;

    protected $fillable = ['vehicle_id', 'width', 'aspect_ratio', 'rim_diameter'];
}
