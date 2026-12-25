<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Astrotomic\Translatable\Contracts\Translatable as TranslatableContract;
use Astrotomic\Translatable\Translatable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class Product extends Model implements TranslatableContract
{
    use \App\Models\Concerns\SearchesTranslations;
    use HasFactory, Translatable, SoftDeletes;

    public const TYPE_TIRE = 'tire';
    public const TYPE_BATTERY = 'battery';
    /** Small add-ons (pressure gauge): sold through the cart, never listed with tyres and batteries. */
    public const TYPE_ACCESSORY = 'accessory';

    public const BADGE_BEST_SELLER = 'best_seller';
    public const BADGE_BEST_CHOICE = 'best_choice';
    public const BADGE_SPECIAL_OFFER = 'special_offer';
    public const BADGE_NEW = 'new';

    protected $fillable = [
        'daftra_id',
        'type',
        'sku',
        'brand_id',
        'category_id',
        'price',
        'sale_price',
        'cost',
        'stock',
        'low_stock_threshold',
        'manufacture_year',
        'manufacturer_warranty_months',
        'agency_warranty_months',
        'expert_rating',
        'virtual_sales_count',
        'virtual_views_count',
        'real_sales_count',
        'real_views_count',
        'sort_order',
        'is_active',
        'is_featured',
        'show_expert_rating',
        'show_sales_count',
        'show_views_count',
        'installation_minutes',
        'video',
        'video_poster',
    ];

    protected $casts = [
        'price' => 'decimal:2',
        'sale_price' => 'decimal:2',
        'cost' => 'decimal:2',
        'expert_rating' => 'decimal:1',
        'is_active' => 'boolean',
        'is_featured' => 'boolean',
        'show_expert_rating' => 'boolean',
        'show_sales_count' => 'boolean',
        'show_views_count' => 'boolean',
    ];

    protected $with = ['translations'];

    public array $translatedAttributes = [
        'name',
        'short_description',
        'description',
        'pattern_name',
        'usage_notes',
        'promo_red',
        'promo_yellow',
        'meta_title',
        'meta_description',
    ];

    public function brand(): BelongsTo
    {
        return $this->belongsTo(Brand::class);
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function images(): HasMany
    {
        return $this->hasMany(ProductImage::class)->orderBy('sort_order');
    }

    public function badges(): HasMany
    {
        return $this->hasMany(ProductBadge::class);
    }

    public function tireSpec(): HasOne
    {
        return $this->hasOne(TireSpec::class);
    }

    public function batterySpec(): HasOne
    {
        return $this->hasOne(BatterySpec::class);
    }

    public function fitments(): HasMany
    {
        return $this->hasMany(Fitment::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }

    public function flashSales(): \Illuminate\Database\Eloquent\Relations\BelongsToMany
    {
        return $this->belongsToMany(FlashSale::class, 'flash_sale_products');
    }

    public function activeFlashSale(): \Illuminate\Database\Eloquent\Relations\BelongsToMany
    {
        $now = now();
        return $this->belongsToMany(FlashSale::class, 'flash_sale_products')
            ->where('is_active', true)
            ->where('starts_at', '<=', $now)
            ->where('ends_at', '>=', $now)
            ->orderByDesc('discount_percent');
    }

    /** Lowest believable price in IQD; placeholder prices (0, 0.01, 70) are below it (audit C-01/C-03). */
    public const MIN_PRICE = 1000;

    // Storefront visibility: active AND a real price (audit C-01: zero-price items were orderable)
    public function scopeActive(Builder $q): Builder
    {
        return $q->where('is_active', true)
            ->where('price', '>=', self::MIN_PRICE)
            ->where(fn ($w) => $w->whereNull('sale_price')->orWhere('sale_price', '>=', self::MIN_PRICE));
    }

    /** Shown in the store. Without a real price it is listed as "ask about the price" and can never be bought. */
    public function scopeListed(Builder $q): Builder
    {
        return $q->where('is_active', true);
    }

    public function getIsSellableAttribute(): bool
    {
        return $this->is_active && (float) ($this->sale_price ?? $this->price) >= self::MIN_PRICE;
    }

    /**
     * Products that fit a vehicle: an explicit fitment row for its years, or a tyre size registered on the vehicle,
     * minus anything the admin excluded for those years.
     */
    public function scopeFitsVehicle(Builder $q, int $vehicleId): Builder
    {
        $row = fn (bool $excluded) => fn ($f) => $f->where('vehicle_id', $vehicleId)->where('is_excluded', $excluded)
            ->whereExists(fn ($v) => $v->selectRaw('1')->from('vehicles')->where('vehicles.id', $vehicleId)
                // the two year ranges must overlap; an empty bound is open-ended
                ->whereRaw('(fitments.year_from IS NULL OR vehicles.year_to IS NULL OR fitments.year_from <= vehicles.year_to)')
                ->whereRaw('(fitments.year_to IS NULL OR vehicles.year_from IS NULL OR fitments.year_to >= vehicles.year_from)'));

        return $q->where(fn ($w) => $w
            ->whereHas('fitments', $row(false))
            ->orWhereHas('tireSpec', fn ($ts) => $ts->whereExists(fn ($e) => $e->selectRaw('1')
                ->from('vehicle_tire_sizes as vts')
                ->where('vts.vehicle_id', $vehicleId)
                ->whereColumn('vts.width', 'tire_specs.width')
                ->whereColumn('vts.aspect_ratio', 'tire_specs.aspect_ratio')
                ->whereColumn('vts.rim_diameter', 'tire_specs.rim_diameter'))))
            ->whereDoesntHave('fitments', $row(true));
    }

    /** What the store lists: tyres and batteries, not add-ons. */
    public function scopeCatalog(Builder $q): Builder
    {
        return $q->where('type', '!=', self::TYPE_ACCESSORY);
    }

    public function scopeOfType(Builder $q, string $type): Builder
    {
        return $q->where('type', $type);
    }

    /** Null unless the images were loaded with the product. */
    public function primaryImageUrl(): ?string
    {
        $image = $this->relationLoaded('images') ? ($this->images->firstWhere('is_primary', true) ?? $this->images->first()) : null;

        return $image ? asset('storage/' . $image->path) : null;
    }

    public function getEffectivePriceAttribute(): float
    {
        $base = (float) ($this->sale_price ?? $this->price);
        // what the storefront shows must be what the cart and checkout charge, so the flash sale counts here
        $flash = $this->relationLoaded('activeFlashSale') ? $this->activeFlashSale->first() : $this->activeFlashSale()->first();

        return $flash ? (float) round($base * (1 - $flash->discount_percent / 100)) : $base;
    }

    public function getDisplaySalesCountAttribute(): int
    {
        return $this->real_sales_count + $this->virtual_sales_count;
    }

    public function getDisplayViewsCountAttribute(): int
    {
        return $this->real_views_count + $this->virtual_views_count;
    }
}
