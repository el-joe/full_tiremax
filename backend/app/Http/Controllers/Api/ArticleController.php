<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Article;
use App\Support\ApiResponse;
use Illuminate\Http\Request;

class ArticleController extends Controller
{
    private function row(Article $a, bool $full = false): array
    {
        return [
            'id' => $a->id,
            'slug' => $a->slug,
            'category' => $a->category,
            'title' => $a->title,
            'excerpt' => $a->excerpt,
            'cover' => $a->cover ? asset('storage/' . $a->cover) : null,
            'video_url' => $a->video_url,
            'published_at' => ($a->published_at ?? $a->created_at)?->toIso8601String(),
        ] + ($full ? ['body' => $a->body] : []);
    }

    public function index(Request $request)
    {
        $items = Article::published()->orderByDesc('published_at')->orderByDesc('id')
            ->when($request->query('category'), fn ($q, $c) => $q->where('category', $c))
            ->limit(min((int) $request->query('limit', 12), 50))->get();

        return ApiResponse::success($items->map(fn ($a) => $this->row($a)));
    }

    public function show(string $slug)
    {
        return ApiResponse::success($this->row(Article::published()->where('slug', $slug)->firstOrFail(), true));
    }
}
