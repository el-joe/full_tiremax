<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ReviewResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type,
            'rating' => $this->rating,
            'comment' => $this->comment,
            'kind' => $this->kind ?? 'text',
            'media_url' => $this->media ? asset('storage/' . $this->media) : null,
            'poster_url' => $this->poster ? asset('storage/' . $this->poster) : null,
            // the name the admin wrote wins: real names are hidden before publishing
            'author_name' => $this->author_name ?: ($this->relationLoaded('customer') ? $this->customer?->name : null),
            'created_at' => $this->created_at?->toIso8601String(),
            'customer' => $this->whenLoaded('customer', fn() => $this->customer ? [
                'id' => $this->customer->id,
                'name' => $this->customer->name,
            ] : ($this->author_name ? ['id' => null, 'name' => $this->author_name] : null)),
        ];
    }
}
