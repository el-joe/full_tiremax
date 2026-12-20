<?php

namespace App\Livewire\Admin\Products;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\ProductBadge;
use Illuminate\Support\Facades\DB;
use Livewire\Attributes\Layout;
use Livewire\Component;
use Livewire\WithFileUploads;
use App\Models\ProductImage;
use Illuminate\Support\Facades\Storage;

class ProductForm extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;
    use WithFileUploads;

    /** @var array<int, \Livewire\Features\SupportFileUploads\TemporaryUploadedFile> */
    public array $newImages = [];

    /** @var \Livewire\Features\SupportFileUploads\TemporaryUploadedFile|null */
    public $videoFile = null;
    public $posterFile = null;
    public ?string $video = null;
    public ?string $videoPoster = null;

    public ?int $productId = null;

    public array $form = [
        'type' => 'tire',
        'sku' => '',
        'brand_id' => null,
        'category_id' => null,
        'price' => 0,
        'sale_price' => null,
        'cost' => null,
        'stock' => 0,
        'low_stock_threshold' => 5,
        'manufacture_year' => null,
        'manufacturer_warranty_months' => 0,
        'agency_warranty_months' => 0,
        'expert_rating' => 0,
        'virtual_sales_count' => 0,
        'virtual_views_count' => 0,
        'show_expert_rating' => true,
        'show_sales_count' => true,
        'show_views_count' => true,
        'installation_minutes' => null,
        'sort_order' => 0,
        'is_active' => true,
        'is_featured' => false,
        'translations' => [
            'ar' => ['name' => '', 'short_description' => '', 'description' => '', 'pattern_name' => '', 'usage_notes' => '', 'promo_red' => '', 'promo_yellow' => ''],
            'en' => ['name' => '', 'short_description' => '', 'description' => '', 'pattern_name' => '', 'usage_notes' => '', 'promo_red' => '', 'promo_yellow' => ''],
        ],
        'tire' => ['width' => null, 'aspect_ratio' => null, 'rim_diameter' => null, 'load_index' => null, 'speed_rating' => null, 'usage_type' => 'summer', 'runflat' => false, 'noise_db' => null, 'weight_kg' => null],
        'battery' => ['voltage' => 12, 'ampere_hour' => null, 'cca' => null, 'battery_type' => '', 'terminal_position' => '', 'size_code' => ''],
    ];

    public array $badges = [];

    public function mount(?int $productId = null): void
    {
        $this->authorizePermission($productId ? 'products.update' : 'products.create');
        $this->productId = $productId;
        if ($productId) {
            $p = Product::with(['translations', 'tireSpec', 'batterySpec', 'badges'])->findOrFail($productId);
            $this->form = array_merge($this->form, [
                'type' => $p->type,
                'sku' => $p->sku,
                'brand_id' => $p->brand_id,
                'category_id' => $p->category_id,
                'price' => (float) $p->price,
                'sale_price' => $p->sale_price ? (float) $p->sale_price : null,
                // the form state travels to the browser, so the cost only goes in for those allowed to see it
                'cost' => $p->cost && $this->can('products.view_cost') ? (float) $p->cost : null,
                'stock' => $p->stock,
                'low_stock_threshold' => $p->low_stock_threshold,
                'manufacture_year' => $p->manufacture_year,
                'manufacturer_warranty_months' => $p->manufacturer_warranty_months,
                'agency_warranty_months' => $p->agency_warranty_months,
                'expert_rating' => (float) $p->expert_rating,
                'virtual_sales_count' => $p->virtual_sales_count,
                'virtual_views_count' => $p->virtual_views_count,
                'show_expert_rating' => $p->show_expert_rating,
                'show_sales_count' => $p->show_sales_count,
                'show_views_count' => $p->show_views_count,
                'installation_minutes' => $p->installation_minutes,
                'sort_order' => $p->sort_order,
                'is_active' => $p->is_active,
                'is_featured' => $p->is_featured,
            ]);
            foreach (['ar', 'en'] as $loc) {
                $t = $p->translate($loc);
                $this->form['translations'][$loc] = [
                    'name' => $t->name ?? '',
                    'short_description' => $t->short_description ?? '',
                    'description' => $t->description ?? '',
                    'pattern_name' => $t->pattern_name ?? '',
                    'usage_notes' => $t->usage_notes ?? '',
                    'promo_red' => $t->promo_red ?? '',
                    'promo_yellow' => $t->promo_yellow ?? '',
                ];
            }
            if ($p->tireSpec) {
                $this->form['tire'] = $p->tireSpec->only(['width', 'aspect_ratio', 'rim_diameter', 'load_index', 'speed_rating', 'usage_type', 'runflat', 'noise_db', 'weight_kg']);
                // selects work on strings; older rows stored the load index with the speed letter ("91H")
                foreach (['width', 'aspect_ratio', 'rim_diameter'] as $k) {
                    $this->form['tire'][$k] = (string) $this->form['tire'][$k];
                }
                $this->form['tire']['load_index'] = preg_replace('/\D/', '', (string) $this->form['tire']['load_index']) ?: null;
            }
            if ($p->batterySpec)
                $this->form['battery'] = $p->batterySpec->only(['voltage', 'ampere_hour', 'cca', 'battery_type', 'terminal_position', 'size_code']);
            $this->badges = $p->badges->pluck('badge')->toArray();
            $this->video = $p->video;
            $this->videoPoster = $p->video_poster;
        }
    }

    private function can(string $permission): bool
    {
        return (bool) auth('admin')->user()?->can($permission);
    }

    /** Allowed values for a tire spec select: active options plus the value the product already has. */
    private function specAllowed(string $type, ?string $current): array
    {
        return array_values(array_unique(array_filter([...array_map('strval', array_keys(\App\Models\TireSpecOption::choices($type))), $current], fn ($v) => $v !== null && $v !== '')));
    }

    protected function rules(): array
    {
        $tire = [];
        if (($this->form['type'] ?? '') === 'tire') {
            $existing = $this->productId ? \App\Models\TireSpec::where('product_id', $this->productId)->first() : null;
            foreach (['width', 'aspect_ratio', 'rim_diameter'] as $k) {
                $tire["form.tire.$k"] = ['required', \Illuminate\Validation\Rule::in($this->specAllowed($k, $existing ? (string) $existing->$k : null))];
            }
            $tire['form.tire.noise_db'] = ['nullable', 'integer', 'between:40,100'];
            $tire['form.tire.weight_kg'] = ['nullable', 'numeric', 'between:0.1,200'];
            $tire['form.tire.load_index'] = ['nullable', \Illuminate\Validation\Rule::in($this->specAllowed('load_index', preg_replace('/\D/', '', (string) $existing?->load_index)))];
            $tire['form.tire.speed_rating'] = ['nullable', \Illuminate\Validation\Rule::in($this->specAllowed('speed_rating', $existing?->speed_rating))];
        }

        if (($this->form['type'] ?? '') === 'battery') {
            $tire['form.battery.voltage'] = ['required', 'integer', 'between:6,48'];
            $tire['form.battery.ampere_hour'] = ['required', 'integer', 'between:1,1000']; // NOT NULL in the table: saving without it was a 500
            $tire['form.battery.cca'] = ['nullable', 'integer', 'between:1,5000'];
        }

        return $tire + [
            'form.type' => ['required', 'in:tire,battery,accessory'],
            'videoFile' => ['nullable', 'file', 'mimetypes:video/mp4,video/webm', 'max:12288'],
            'posterFile' => ['nullable', 'mimes:jpg,jpeg,png,webp,avif', 'max:2048'],
            // soft-deleted products still hold their SKU in the unique index, so don't exclude them
            'form.sku' => ['required', 'string', 'max:80', \Illuminate\Validation\Rule::unique('products', 'sku')->ignore($this->productId)],
            'form.brand_id' => ['required', 'integer', 'exists:brands,id'],
            'form.category_id' => ['nullable', 'integer', 'exists:categories,id'],
            'form.price' => ['required', 'numeric', 'min:' . \App\Models\Product::MIN_PRICE],
            // >50% off needs a super-admin (Gate::before) — audit C-03
            'form.sale_price' => ['nullable', 'numeric', 'min:' . \App\Models\Product::MIN_PRICE, 'lt:form.price', function ($attr, $value, $fail) {
                $price = (float) ($this->form['price'] ?? 0);
                if ($value !== null && $value !== '' && $price > 0 && (float) $value < $price * 0.5
                    && !auth('admin')->user()?->can('products.deep_discount')) {
                    $fail(__('messages.admin.deep_discount_blocked'));
                }
            }],
            'form.stock' => ['integer', 'min:0'],
            'form.expert_rating' => ['nullable', 'numeric', 'between:0,5'],
            'form.virtual_sales_count' => ['nullable', 'integer', 'min:0'],
            'form.virtual_views_count' => ['nullable', 'integer', 'min:0'],
            'form.installation_minutes' => ['nullable', 'integer', 'between:1,600'],
            'newImages.*' => ['mimes:jpg,jpeg,png,webp,avif', 'max:4096'],
            'form.translations.ar.name' => ['required', 'string'],
            'form.translations.en.name' => ['required', 'string'],
            'form.translations.*.promo_red' => ['nullable', 'string', 'max:80'],
            'form.translations.*.promo_yellow' => ['nullable', 'string', 'max:80'],
        ];
    }

    public function save(): mixed
    {
        $this->authorizePermission($this->productId ? 'products.update' : 'products.create');
        $this->validate();
        return DB::transaction(function () {
            $p = $this->productId ? Product::with('translations')->findOrFail($this->productId) : new Product();
            $p->fill([
                'type' => $this->form['type'],
                'sku' => $this->form['sku'],
                'brand_id' => (int) $this->form['brand_id'],
                'category_id' => $this->form['category_id'] ?: null,
                'price' => (float) $this->form['price'],
                'sale_price' => $this->form['sale_price'] !== null && $this->form['sale_price'] !== '' ? (float) $this->form['sale_price'] : null,
                'low_stock_threshold' => (int) $this->form['low_stock_threshold'],
                'manufacture_year' => $this->form['manufacture_year'] ?: null,
                'manufacturer_warranty_months' => (int) $this->form['manufacturer_warranty_months'],
                'agency_warranty_months' => (int) $this->form['agency_warranty_months'],
                'expert_rating' => (float) $this->form['expert_rating'],
                'virtual_sales_count' => (int) $this->form['virtual_sales_count'],
                'virtual_views_count' => (int) $this->form['virtual_views_count'],
                'show_expert_rating' => (bool) $this->form['show_expert_rating'],
                'show_sales_count' => (bool) $this->form['show_sales_count'],
                'show_views_count' => (bool) $this->form['show_views_count'],
                'installation_minutes' => $this->form['installation_minutes'] ?: null,
                'sort_order' => (int) $this->form['sort_order'],
                'is_active' => (bool) $this->form['is_active'],
                'is_featured' => (bool) $this->form['is_featured'],
            ]);
            foreach (['video' => 'videoFile', 'video_poster' => 'posterFile'] as $column => $upload) {
                if ($this->$upload) {
                    Storage::disk('public')->delete((string) $p->$column);
                    // the video passes through unchanged, the poster becomes AVIF
                    $p->$column = \App\Support\ImageStore::put($this->$upload, 'products/video', 1280);
                }
            }
            if ($this->can('products.view_cost')) {
                $p->cost = $this->form['cost'] !== null && $this->form['cost'] !== '' ? (float) $this->form['cost'] : null;
            }
            if ($this->can('products.update_stock')) {
                $p->stock = (int) $this->form['stock'];
            }
            $p->save();
            foreach ($this->form['translations'] as $loc => $tr) {
                foreach (['promo_red', 'promo_yellow'] as $k) {
                    $tr[$k] = trim((string) ($tr[$k] ?? '')) ?: null;
                }
                $p->translateOrNew($loc)->fill($tr);
            }
            $p->save();

            if ($this->form['type'] === 'tire') {
                $p->tireSpec()->updateOrCreate([], array_map(fn ($v) => $v === '' ? null : $v, $this->form['tire']));
                $p->batterySpec()->delete();
            } elseif ($this->form['type'] === 'battery') {
                $p->batterySpec()->updateOrCreate([], array_map(fn ($v) => $v === '' ? null : $v, $this->form['battery']));
                $p->tireSpec()->delete();
            } else {
                $p->tireSpec()->delete();
                $p->batterySpec()->delete();
            }

            foreach ($this->newImages as $file) {
                $hasPrimary = $p->images()->where('is_primary', true)->exists();
                $p->images()->create([
                    'path' => \App\Support\ImageStore::put($file, 'products', 1600),
                    'is_primary' => !$hasPrimary,
                    'sort_order' => (int) $p->images()->max('sort_order') + 1,
                ]);
            }
            $this->newImages = [];

            $p->badges()->delete();
            foreach ($this->badges as $badge) {
                ProductBadge::create(['product_id' => $p->id, 'badge' => $badge]);
            }

            $this->productId = $p->id;
            $this->dispatch('toast', icon: 'success', title: __('messages.success'));
            return redirect()->route('admin.products.edit', $p->id);
        });
    }

    public function removeImage(int $imageId): void
    {
        $this->authorizePermission('products.update');
        $img = ProductImage::where('product_id', $this->productId)->findOrFail($imageId);
        Storage::disk('public')->delete($img->path);
        $wasPrimary = $img->is_primary;
        $img->delete();
        if ($wasPrimary) {
            ProductImage::where('product_id', $this->productId)->orderBy('sort_order')->first()?->update(['is_primary' => true]);
        }
    }

    /** @param string $column video | video_poster */
    public function removeMedia(string $column): void
    {
        $this->authorizePermission('products.update');
        abort_unless(in_array($column, ['video', 'video_poster'], true), 404);
        $p = Product::findOrFail($this->productId);
        Storage::disk('public')->delete((string) $p->$column);
        $p->update([$column => null]);
        $this->{$column === 'video' ? 'video' : 'videoPoster'} = null;
    }

    public function makePrimary(int $imageId): void
    {
        $this->authorizePermission('products.update');
        ProductImage::where('product_id', $this->productId)->update(['is_primary' => false]);
        ProductImage::where('product_id', $this->productId)->whereKey($imageId)->update(['is_primary' => true]);
    }

    #[Layout('components.admin.layout', ['title' => 'Product'])]
    public function render()
    {
        $brands = Brand::active()->get();
        $categories = Category::where('is_active', true)->get();
        $allBadges = [
            Product::BADGE_BEST_SELLER,
            Product::BADGE_BEST_CHOICE,
            Product::BADGE_SPECIAL_OFFER,
            Product::BADGE_NEW,
        ];
        $images = $this->productId ? ProductImage::where('product_id', $this->productId)->orderBy('sort_order')->get() : collect();
        // option lists managed in admin → Tire specs; keep the product's current value selectable even if deactivated
        $specChoices = [];
        foreach (['width', 'aspect_ratio', 'rim_diameter', 'load_index', 'speed_rating'] as $type) {
            $choices = \App\Models\TireSpecOption::choices($type);
            $cur = (string) ($this->form['tire'][$type] ?? '');
            if ($cur !== '' && ! array_key_exists($cur, $choices)) {
                $choices[$cur] = $cur;
            }
            $specChoices[$type] = collect($choices)->map(fn ($label, $v) => ['value' => (string) $v, 'label' => $type === 'rim_diameter' ? 'R' . $label : (string) $label])->values()->all();
        }

        return view('livewire.admin.products.product-form', compact('brands', 'categories', 'allBadges', 'images', 'specChoices'));
    }
}
