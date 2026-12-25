<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        // Flash sale awareness
        $activeFlashSale = $this->relationLoaded('activeFlashSale') ? $this->activeFlashSale->first() : null;
        $isFlashSale = $activeFlashSale !== null;

        // no real price yet: the storefront shows "ask about the price", never a placeholder amount
        $priced = $this->is_sellable;

        return [
            'id' => $this->id,
            'ask_price' => !$priced,
            'sku' => $this->sku,
            'type' => $this->type,
            'name' => $this->displayName(),
            'short_description' => $this->short_description,
            // audit H-03: home cards never show the long description; it doubled the home HTML
            'description' => $this->when(!$request->is('api/v1/home'), $this->description),
            'pattern_name' => $this->pattern_name,
            'usage_notes' => $this->usage_notes,
            'promo_red' => $this->promo_red,
            'promo_yellow' => $this->promo_yellow,
            'price' => $priced ? (float) $this->price : 0.0,
            'sale_price' => $priced && $this->sale_price ? (float) $this->sale_price : null,
            'effective_price' => $priced ? $this->effective_price : 0.0,
            'has_discount' => $priced && $this->effective_price < (float) $this->price, // sale price or a running flash sale
            'is_flash_sale' => $isFlashSale,
            'flash_sale' => $isFlashSale ? [
                'id' => $activeFlashSale->id,
                'title' => $activeFlashSale->title,
                'discount_percent' => (float) $activeFlashSale->discount_percent,
                'ends_at' => $activeFlashSale->ends_at->toIso8601String(),
                'countdown_seconds' => (int) max(0, now()->diffInSeconds($activeFlashSale->ends_at)),
            ] : null,
            'stock' => $this->stock,
            'in_stock' => $this->stock > 0,
            'manufacture_year' => $this->manufacture_year,
            'manufacturer_warranty_months' => $this->manufacturer_warranty_months,
            'agency_warranty_months' => $this->agency_warranty_months,
            'expert_rating' => $this->show_expert_rating && $this->expert_rating > 0 ? (float) $this->expert_rating : null,
            // 0 hides the line in the web and app storefronts
            'sales_count' => $this->show_sales_count ? $this->display_sales_count : 0,
            'views_count' => $this->show_views_count ? $this->display_views_count : 0,
            'installation_minutes' => $this->installation_minutes,
            'rating_avg' => $this->when($this->reviews_avg_rating !== null, fn () => round((float) $this->reviews_avg_rating, 1)),
            'reviews_count' => $this->whenCounted('reviews'),
            'is_featured' => $this->is_featured,
            'badges' => $this->whenLoaded('badges', fn() => $this->badges->pluck('badge')),
            'images' => $this->whenLoaded('images', fn() => $this->images->map(fn($i) => [
                'url' => asset('storage/' . $i->path),
                'is_primary' => $i->is_primary,
            ])),
            'video' => $this->video ? [
                'url' => asset('storage/' . $this->video),
                'poster' => $this->video_poster ? asset('storage/' . $this->video_poster) : null,
            ] : null,
            'primary_image' => $this->whenLoaded('images', fn() => $this->primaryImageUrl()),
            'brand' => new BrandResource($this->whenLoaded('brand')),
            'category' => new CategoryResource($this->whenLoaded('category')),
            'tire_spec' => $this->whenLoaded('tireSpec', fn() => $this->tireSpec ? [
                'width' => $this->tireSpec->width,
                'aspect_ratio' => $this->tireSpec->aspect_ratio,
                'rim_diameter' => $this->tireSpec->rim_diameter,
                'load_index' => $this->tireSpec->load_index,
                'speed_rating' => $this->tireSpec->speed_rating,
                'usage_type' => $this->tireSpec->usage_type,
                'runflat' => $this->tireSpec->runflat,
                'noise_db' => $this->tireSpec->noise_db,
                'weight_kg' => $this->tireSpec->weight_kg !== null ? (float) $this->tireSpec->weight_kg : null,
                'size_string' => $this->tireSpec->size_string,
            ] : null),
            'battery_spec' => $this->whenLoaded('batterySpec', fn() => $this->batterySpec ? [
                'voltage' => $this->batterySpec->voltage,
                'ampere_hour' => $this->batterySpec->ampere_hour,
                'cca' => $this->batterySpec->cca,
                'battery_type' => $this->batterySpec->battery_type,
                'terminal_position' => $this->batterySpec->terminal_position,
                'size_code' => $this->batterySpec->size_code,
            ] : null),
        ];
    }

    /** Audit M-11: a name that is only the brand ("بريدجستون") gets pattern + size appended. */
    private function displayName(): string
    {
        $name = trim((string) $this->name);
        $brand = $this->relationLoaded('brand') ? trim((string) $this->brand?->name) : '';
        if ($name !== '' && $brand !== '' && mb_strtolower($name) !== mb_strtolower($brand)) {
            return $name;
        }
        $size = $this->relationLoaded('tireSpec') ? $this->tireSpec?->size_string : null;
        return trim(implode(' ', array_filter([$name ?: $brand, $this->pattern_name, $size]))) ?: $name;
    }
}
