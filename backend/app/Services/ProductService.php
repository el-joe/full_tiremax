<?php

namespace App\Services;

use App\Models\Product;
use App\Models\ProductView;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

class ProductService
{
    public function paginate(array $filters): LengthAwarePaginator
    {
        return $this->buildQuery($filters)
            ->paginate((int) ($filters['per_page'] ?? 15));
    }

    public function buildQuery(array $filters): Builder
    {
        $q = Product::query()
            ->listed()
            ->with(['brand', 'brand.translations', 'category', 'category.translations', 'images', 'badges', 'tireSpec', 'batterySpec', 'activeFlashSale', 'translations'])
            ->withCount(['reviews as reviews_count' => fn($q) => $q->where('is_approved', true)])
            ->withAvg(['reviews as reviews_avg_rating' => fn($q) => $q->where('is_approved', true)], 'rating');

        if (!empty($filters['type'])) {
            $q->ofType($filters['type']);
        } elseif (empty($filters['ids'])) {
            $q->catalog();
        }

        if (!empty($filters['ids'])) {
            $q->whereIn('id', array_slice(array_filter(array_map('intval', (array) $filters['ids'])), 0, 24)); // compare sends 3, guest favourites (kept on the device) up to a page
        }

        if (!empty($filters['brand_id'])) {
            $q->whereIn('brand_id', (array) $filters['brand_id']);
        }

        if (!empty($filters['category_id'])) {
            $q->where('category_id', $filters['category_id']);
        }

        if (!empty($filters['badge'])) {
            $badge = $filters['badge'];
            if ($badge === Product::BADGE_SPECIAL_OFFER) {
                // "special offers" = explicitly badged products + anything with a sale price
                // (same definition the home page uses for its offers section)
                $q->where(fn($qb) => $qb
                    ->whereHas('badges', fn($b) => $b->where('badge', $badge))
                    ->orWhereNotNull('sale_price'));
            } else {
                $q->whereHas('badges', fn($qb) => $qb->where('badge', $badge));
            }
        }

        // filter on the price shown on the card, not the crossed-out one
        if (!empty($filters['min_price'])) {
            $q->where(DB::raw('COALESCE(sale_price, price)'), '>=', $filters['min_price']);
        }

        if (!empty($filters['max_price'])) {
            $q->where(DB::raw('COALESCE(sale_price, price)'), '<=', $filters['max_price']);
        }

        if (!empty($filters['search'])) {
            $term = trim($filters['search']);
            if ($size = \App\Support\TireSize::parse($term)) {
                // a full size typed in the search box ("205/55R16") matches the tire spec
                $q->whereHas('tireSpec', fn($qb) => $qb->where($size));
            } else {
                $type = \App\Support\SearchSynonyms::type($term);
                if ($type) {
                    $q->ofType($type);
                } else {
                    $like = '%' . addcslashes($term, '%_\\') . '%';
                    $q->where(fn ($w) => $w
                        ->whereHas('translations', fn ($t) => $t->where('name', 'like', $like)->orWhere('pattern_name', 'like', $like))
                        ->orWhereHas('brand.translations', fn ($b) => $b->where('name', 'like', $like))
                        ->orWhere('sku', 'like', $like));
                }
            }
        }

        // Tire size filter
        foreach (['width', 'aspect_ratio', 'rim_diameter'] as $key) {
            if (!empty($filters[$key])) {
                $q->whereHas('tireSpec', fn($qb) => $qb->where($key, $filters[$key]));
            }
        }

        // Country of origin (brand country) and production year
        if (!empty($filters['origin'])) {
            $q->whereHas('brand', fn($qb) => $qb->whereIn('country', (array) $filters['origin']));
        }
        if (!empty($filters['production_year'])) {
            $q->where('manufacture_year', (int) $filters['production_year']);
        }

        if (!empty($filters['vehicle_id'])) {
            $q->fitsVehicle((int) $filters['vehicle_id']);
        }

        if (!empty($filters['usage_type'])) {
            $q->whereHas('tireSpec', fn($qb) => $qb->whereIn('usage_type', (array) $filters['usage_type']));
        }
        if (!empty($filters['speed_rating'])) {
            $q->whereHas('tireSpec', fn($qb) => $qb->where('speed_rating', $filters['speed_rating']));
        }
        if (!empty($filters['max_noise'])) {
            $q->whereHas('tireSpec', fn($qb) => $qb->where('noise_db', '<=', (int) $filters['max_noise']));
        }
        if (!empty($filters['min_rating'])) {
            $q->whereRaw('(SELECT AVG(r.rating) FROM reviews r WHERE r.product_id = products.id AND r.is_approved = 1) >= ?', [(float) $filters['min_rating']]);
        }
        if (filter_var($filters['in_stock'] ?? false, FILTER_VALIDATE_BOOLEAN)) {
            $q->where('stock', '>', 0);
        }

        $sort = $filters['sort'] ?? 'sort_order';
        $dir = $filters['direction'] ?? 'asc';
        $allowed = ['sort_order', 'price', 'created_at', 'expert_rating', 'real_sales_count'];
        if (!in_array($sort, $allowed, true)) {
            $sort = 'sort_order';
        }
        $dir = $dir === 'desc' ? 'desc' : 'asc';
        // client 2026-12-25: what can be bought leads every list, before paging: in stock, then priced
        // shortcut: a running flash sale is not in the SQL order, add a join if flash prices must sort exactly
        $q->orderByRaw('stock > 0 desc')->orderByRaw('COALESCE(sale_price, price) >= ? desc', [Product::MIN_PRICE]);
        $q->orderByRaw($sort === 'price' ? "COALESCE(sale_price, price) $dir" : "$sort $dir");
        $q->orderBy('products.id', 'desc');

        return $q;
    }

    public function trackView(Product $product, ?int $customerId, ?string $ip, ?string $ua): void
    {
        ProductView::create([
            'product_id' => $product->id,
            'customer_id' => $customerId,
            'ip' => $ip,
            'user_agent' => $ua,
        ]);
        $product->increment('real_views_count');
    }

    public function relatedProducts(Product $product, int $limit = 8): \Illuminate\Database\Eloquent\Collection
    {
        // a tyre's first neighbours are the ones a customer can take instead: same size, in stock, any brand
        $spec = $product->tireSpec;
        $sameSize = fn ($q) => $q->where(['width' => $spec->width, 'aspect_ratio' => $spec->aspect_ratio, 'rim_diameter' => $spec->rim_diameter]);

        return Product::active()
            ->ofType($product->type)
            ->where('id', '!=', $product->id)
            ->where(function ($q) use ($product, $spec, $sameSize) {
                $q->where('brand_id', $product->brand_id)
                    ->orWhere('category_id', $product->category_id)
                    ->when($spec, fn ($w) => $w->orWhereHas('tireSpec', $sameSize));
            })
            ->when($spec, fn ($q) => $q
                ->withExists(['tireSpec as same_size' => $sameSize])
                ->orderByRaw('same_size AND stock > 0 desc')
                ->orderByRaw('COALESCE(sale_price, price)'))
            ->with(['brand', 'brand.translations', 'images', 'badges', 'translations', 'tireSpec', 'batterySpec', 'activeFlashSale'])
            ->limit($limit)
            ->get();
    }

    public function create(array $data): Product
    {
        return DB::transaction(function () use ($data) {
            $product = Product::create($data['core']);

            $product->translations()->createMany($this->buildTranslations($data['translations'] ?? []));

            if (!empty($data['tire_spec'])) {
                $product->tireSpec()->create($data['tire_spec']);
            }
            if (!empty($data['battery_spec'])) {
                $product->batterySpec()->create($data['battery_spec']);
            }
            if (!empty($data['badges'])) {
                foreach ($data['badges'] as $b) {
                    $product->badges()->create(['badge' => $b]);
                }
            }
            if (!empty($data['images'])) {
                foreach ($data['images'] as $i => $img) {
                    $product->images()->create([
                        'path' => $img['path'],
                        'is_primary' => $i === 0,
                        'sort_order' => $i,
                    ]);
                }
            }
            return $product->load(['brand', 'category', 'translations', 'tireSpec', 'batterySpec', 'badges', 'images']);
        });
    }

    public function update(Product $product, array $data): Product
    {
        return DB::transaction(function () use ($product, $data) {
            $product->update($data['core'] ?? []);

            foreach ($data['translations'] ?? [] as $locale => $tr) {
                $product->translateOrNew($locale)->fill($tr);
            }
            $product->save();

            if (array_key_exists('tire_spec', $data)) {
                if ($data['tire_spec']) {
                    $product->tireSpec()->updateOrCreate(['product_id' => $product->id], $data['tire_spec']);
                } else {
                    $product->tireSpec()?->delete();
                }
            }
            if (array_key_exists('battery_spec', $data)) {
                if ($data['battery_spec']) {
                    $product->batterySpec()->updateOrCreate(['product_id' => $product->id], $data['battery_spec']);
                } else {
                    $product->batterySpec()?->delete();
                }
            }
            if (array_key_exists('badges', $data)) {
                $product->badges()->delete();
                foreach ((array) $data['badges'] as $b) {
                    $product->badges()->create(['badge' => $b]);
                }
            }

            return $product->fresh(['brand', 'category', 'translations', 'tireSpec', 'batterySpec', 'badges', 'images']);
        });
    }

    public function delete(Product $product): void
    {
        $product->delete();
    }

    protected function buildTranslations(array $translations): array
    {
        $rows = [];
        foreach ($translations as $locale => $values) {
            $rows[] = array_merge(['locale' => $locale], $values);
        }
        return $rows;
    }
}
