<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ServiceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'slug' => $this->slug,
            'name' => $this->name,
            'description' => $this->description,
            'long_description' => $this->long_description,
            'video' => $this->video ? [
                'url' => asset('storage/' . $this->video),
                'poster' => $this->video_poster ? asset('storage/' . $this->video_poster) : null,
            ] : null,
            'faqs' => array_values($this->faqs ?? []),
            'icon' => $this->icon,
            'image_url' => $this->image ? asset('storage/' . $this->image) : null,
            'duration_minutes' => $this->duration_minutes,
            'price' => (float) $this->price,
        ];
    }
}
