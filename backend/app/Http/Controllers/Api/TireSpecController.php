<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\TireSpecOption;
use App\Support\ApiResponse;

class TireSpecController extends Controller
{
    /** Active tire spec option lists (admin → Tire specs) used by the website's size filters. */
    public function options()
    {
        $out = [];
        foreach (TireSpecOption::TYPES as $type) {
            $out[$type] = TireSpecOption::ofType($type)->where('is_active', true)->orderBy('sort_order')->orderBy('id')->get(['value', 'label'])
                ->map(fn ($o) => ['value' => $o->value, 'label' => $o->label ?: $o->value])->all();
        }

        return ApiResponse::success($out);
    }
}
