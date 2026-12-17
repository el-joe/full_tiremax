<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Review;
use App\Support\ApiResponse;

/** Site-wide testimonials for the home page: approved 4★+ customer reviews. */
class SiteReviewController extends Controller
{
    public function index()
    {
        $q = Review::where('is_approved', true)->whereNotNull('comment')->where('comment', '!=', '');
        $items = (clone $q)->where('rating', '>=', 4)->with('customer:id,name')->latest()->limit(9)->get();

        return ApiResponse::success([
            'average' => round((float) Review::where('is_approved', true)->avg('rating'), 1),
            'count' => Review::where('is_approved', true)->count(),
            'items' => $items->map(fn ($r) => [
                'id' => $r->id,
                'rating' => $r->rating,
                'comment' => $r->comment,
                'name' => $r->customer?->name ?? $r->author_name,
                'created_at' => $r->created_at?->toIso8601String(),
            ]),
        ]);
    }
}
