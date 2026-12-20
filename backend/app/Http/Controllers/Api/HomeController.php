<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\BrandResource;
use App\Http\Resources\GovernorateResource;
use App\Http\Resources\ProductResource;
use App\Models\Brand;
use App\Models\Governorate;
use App\Models\Product;
use App\Support\ApiResponse;

class HomeController extends Controller
{
    public function index()
    {
        $featured = Product::active()->where('stock', '>', 0)
            ->where('is_featured', true)
            ->with(['brand', 'brand.translations', 'images', 'badges', 'tireSpec', 'batterySpec', 'translations'])
            ->orderBy('sort_order')
            ->limit(12)
            ->get();

        $bestSellers = Product::active()->where('stock', '>', 0)
            ->whereHas('badges', fn($q) => $q->where('badge', Product::BADGE_BEST_SELLER))
            ->with(['brand', 'brand.translations', 'images', 'badges', 'translations'])
            ->limit(8)
            ->get();

        $newArrivals = Product::active()->where('stock', '>', 0)
            ->whereHas('badges', fn($q) => $q->where('badge', Product::BADGE_NEW))
            ->with(['brand', 'brand.translations', 'images', 'badges', 'translations'])
            ->latest()
            ->limit(8)
            ->get();

        $offers = Product::active()->where('stock', '>', 0)
            ->where(fn($q) => $q
                ->whereNotNull('sale_price')
                ->orWhereHas('badges', fn($b) => $b->where('badge', Product::BADGE_SPECIAL_OFFER)))
            ->with(['brand', 'brand.translations', 'images', 'badges', 'translations'])
            ->limit(8)
            ->get();

        $w = ['brand', 'brand.translations', 'images', 'badges', 'tireSpec', 'translations', 'activeFlashSale'];
        // New sections: best sellers (admin badge first, then real sales) and hot offers with countdowns
        $topSellers = Product::active()->catalog()->where('stock', '>', 0)->with($w)
            ->orderByRaw('(select count(*) from product_badges pb where pb.product_id = products.id and pb.badge = ?) desc', [Product::BADGE_BEST_SELLER])
            ->orderByDesc('real_sales_count')->orderBy('sort_order')->limit(8)->get();
        $hotOffers = Product::active()->where('stock', '>', 0)->with($w)
            ->where(fn($q) => $q->whereNotNull('sale_price')->orWhereHas('activeFlashSale'))
            ->orderByDesc('id')->limit(8)->get();

        return ApiResponse::success([
            'top_sellers' => ProductResource::collection($topSellers),
            'hot_offers' => ProductResource::collection($hotOffers),
            'featured' => ProductResource::collection($featured),
            'best_sellers' => ProductResource::collection($bestSellers),
            'new_arrivals' => ProductResource::collection($newArrivals),
            'offers' => ProductResource::collection($offers),
            'brands' => BrandResource::collection(Brand::where('is_active', true)->whereHas('products', fn ($p) => $p->active())->with('translations')->orderBy('sort_order')->get()),
            'governorates' => GovernorateResource::collection(Governorate::where('is_active', true)->with('translations')->orderBy('sort_order')->get()),
        ]);
    }
}
