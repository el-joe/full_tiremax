<?php

namespace App\Services\ProductImport;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\ProductBadge;
use App\Models\TireSize;
use App\Models\TireSpecOption;
use App\Support\TireSize as SizeParser;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use PhpOffice\PhpSpreadsheet\IOFactory;

/**
 * Excel/CSV product import in three steps: read() the file, plan() every row (nothing is written), apply() the plan.
 * The same plan() is used for the preview and for the real import, so what the admin confirms is what happens.
 */
class ProductImporter
{
    public const MODE_UPSERT = 'upsert';
    public const MODE_CREATE_ONLY = 'create_only';

    // ── reading ──────────────────────────────────────────────────────────────

    /**
     * @return array{rows: array<int, array<string, mixed>>, ignored: string[]}  rows keyed by their Excel row number
     */
    public function read(string $path): array
    {
        try {
            $reader = IOFactory::createReaderForFile($path);
            $reader->setReadDataOnly(true);
            $sheet = $reader->load($path)->getSheet(0);
            $data = $sheet->toArray(null, false, false, false);
        } catch (\Throwable $e) {
            Log::info('product import: unreadable file', ['error' => $e->getMessage()]);
            throw new ImportFileException(__('messages.admin.import.file_unreadable'));
        }

        $headerRow = null;
        foreach ($data as $i => $cells) {
            if ($this->rowHasValue($cells)) {
                $headerRow = $i;
                break;
            }
        }
        if ($headerRow === null) {
            throw new ImportFileException(__('messages.admin.import.file_empty'));
        }

        $map = ProductImportSchema::headerMap();
        $columns = [];   // column index => key
        $ignored = [];
        foreach ($data[$headerRow] as $c => $cell) {
            $label = trim((string) $cell);
            if ($label === '') {
                continue;
            }
            $key = $map[ProductImportSchema::normalize($label)] ?? null;
            if ($key && ! in_array($key, $columns, true)) {
                $columns[$c] = $key;
            } elseif (! $key) {
                $ignored[] = $label;
            }
        }
        $missing = array_diff(ProductImportSchema::requiredKeys(), $columns);
        if ($missing) {
            throw new ImportFileException(__('messages.admin.import.missing_columns', ['cols' => implode('، ', array_map(fn ($k) => ProductImportSchema::label($k), $missing))]));
        }

        $rows = [];
        foreach ($data as $i => $cells) {
            if ($i <= $headerRow || ! $this->rowHasValue($cells)) {
                continue;
            }
            $row = [];
            foreach ($columns as $c => $key) {
                $row[$key] = $cells[$c] ?? null;
            }
            $rows[$i + 1] = $row;
            if (count($rows) > ProductImportSchema::MAX_ROWS) {
                throw new ImportFileException(__('messages.admin.import.too_many_rows', ['rows' => ProductImportSchema::MAX_ROWS]));
            }
        }
        if (! $rows) {
            throw new ImportFileException(__('messages.admin.import.file_empty'));
        }

        return ['rows' => $rows, 'ignored' => $ignored];
    }

    private function rowHasValue(array $cells): bool
    {
        foreach ($cells as $v) {
            if ($v !== null && trim((string) $v) !== '') {
                return true;
            }
        }

        return false;
    }

    // ── planning (no writes) ─────────────────────────────────────────────────

    /**
     * @param  array<int, array<string, mixed>>  $rows
     * @return array{rows: array<int, array>, stats: array<string,int>, related: array<string, string[]>}
     */
    public function plan(array $rows, string $mode = self::MODE_UPSERT, int $defaultStock = 0): array
    {
        $lookup = $this->lookups();
        $plan = [];
        $seen = [];
        $related = ['brands' => [], 'categories' => [], 'width' => [], 'aspect_ratio' => [], 'rim_diameter' => [], 'load_index' => [], 'speed_rating' => [], 'sizes' => []];

        // pass 1: normalise every row
        foreach ($rows as $n => $raw) {
            [$d, $errors, $warnings] = $this->normalize($raw, $defaultStock);
            $plan[$n] = ['row' => $n, 'data' => $d, 'errors' => $errors, 'warnings' => $warnings, 'action' => 'error', 'sku' => $d['sku'] ?? null];
        }

        // existing products by SKU (one query, trashed ones included so a deleted SKU is reported, not duplicated)
        $skus = collect($plan)->pluck('sku')->filter()->unique()->values();
        $existing = [];
        foreach ($skus->chunk(500) as $chunk) {
            foreach (Product::withTrashed()->whereIn('sku', $chunk->all())->get(['id', 'sku', 'type', 'deleted_at']) as $p) {
                $existing[mb_strtolower($p->sku)] = $p;
            }
        }

        // pass 2: decide the action and collect what will be created on the way
        foreach ($plan as $n => &$r) {
            $d = $r['data'];
            if (! $r['errors'] && $r['sku']) {
                $skuKey = mb_strtolower($r['sku']);
                if (isset($seen[$skuKey])) {
                    $r['errors'][] = __('messages.admin.import.err.duplicate', ['row' => $seen[$skuKey]]);
                } else {
                    $seen[$skuKey] = $n;
                    $p = $existing[$skuKey] ?? null;
                    if ($p?->trashed()) {
                        $r['errors'][] = __('messages.admin.import.err.sku_deleted', ['sku' => $r['sku']]);
                    } elseif ($p && $p->type !== $d['type']) {
                        $r['errors'][] = __('messages.admin.import.err.type_mismatch', ['type' => $p->type]);
                    } elseif ($p) {
                        $r['action'] = $mode === self::MODE_CREATE_ONLY ? 'skip' : 'update';
                        $r['product_id'] = $p->id;
                    } else {
                        $r['action'] = 'create';
                    }
                }
            }
            if (in_array($r['action'], ['create', 'update'], true)) {
                $this->collectRelated($d, $lookup, $related, $r['warnings']);
            }
            if ($r['errors']) {
                $r['action'] = 'error';
            }
        }
        unset($r);

        $count = fn (string $a) => collect($plan)->where('action', $a)->count();

        return [
            'rows' => $plan,
            'stats' => ['total' => count($plan), 'create' => $count('create'), 'update' => $count('update'), 'skip' => $count('skip'), 'error' => $count('error')],
            'related' => array_map(fn ($v) => array_values(array_unique($v)), $related),
        ];
    }

    private function lookups(): array
    {
        $brands = [];
        foreach (Brand::withoutGlobalScopes()->with('translations')->get() as $b) {
            foreach ($b->translations as $t) {
                $brands[ProductImportSchema::normalize($t->name)] = $b;
            }
            $brands[ProductImportSchema::normalize($b->slug)] = $b;
        }
        $categories = [];
        foreach (Category::withoutGlobalScopes()->with('translations')->get() as $c) {
            foreach ($c->translations as $t) {
                $categories[$c->product_type . '|' . ProductImportSchema::normalize($t->name)] = $c;
            }
            $categories[$c->product_type . '|' . ProductImportSchema::normalize($c->slug)] = $c;
        }
        $options = [];
        foreach (TireSpecOption::all(['type', 'value', 'is_active']) as $o) {
            $options[$o->type][$o->value] = $o;
        }
        $sizes = TireSize::all(['width', 'aspect_ratio', 'rim_diameter'])->mapWithKeys(fn ($s) => ["{$s->width}/{$s->aspect_ratio}/{$s->rim_diameter}" => true])->all();

        return compact('brands', 'categories', 'options', 'sizes');
    }

    private function collectRelated(array $d, array $lookup, array &$related, array &$warnings): void
    {
        $bk = ProductImportSchema::normalize($d['brand']);
        if (! isset($lookup['brands'][$bk])) {
            $related['brands'][] = $d['brand'];
        } else {
            $country = $lookup['brands'][$bk]->country;
            if ($country && $d['origin'] && ProductImportSchema::normalize($country) !== ProductImportSchema::normalize($d['origin'])) {
                $warnings[] = __('messages.admin.import.warn.origin', ['country' => $country]);
            }
        }
        if ($d['category'] && ! isset($lookup['categories'][$d['type'] . '|' . ProductImportSchema::normalize($d['category'])])) {
            $related['categories'][] = $d['category'];
        }
        if ($d['type'] !== Product::TYPE_TIRE) {
            return;
        }
        foreach (['width', 'aspect_ratio', 'rim_diameter'] as $k) {
            $this->noteOption($k, (string) $d['spec'][$k], $lookup, $related, $warnings);
        }
        foreach (['load_index', 'speed_rating'] as $k) {
            if (($d['spec'][$k] ?? null) !== null) {
                $this->noteOption($k, (string) $d['spec'][$k], $lookup, $related, $warnings);
            }
        }
        if (! isset($lookup['sizes']["{$d['spec']['width']}/{$d['spec']['aspect_ratio']}/{$d['spec']['rim_diameter']}"])) {
            $related['sizes'][] = "{$d['spec']['width']}/{$d['spec']['aspect_ratio']} R{$d['spec']['rim_diameter']}";
        }
    }

    private function noteOption(string $type, string $value, array $lookup, array &$related, array &$warnings): void
    {
        $o = $lookup['options'][$type][$value] ?? null;
        if (! $o) {
            $related[$type][] = $value;
        } elseif (! $o->is_active) {
            $warnings[] = __('messages.admin.import.warn.inactive', ['value' => $value]);
        }
    }

    // ── row normalisation / validation ───────────────────────────────────────

    /** @return array{0: array, 1: string[], 2: string[]} [data, errors, warnings] */
    private function normalize(array $raw, int $defaultStock): array
    {
        $errors = [];
        $warnings = [];
        $f = fn (string $k) => ProductImportSchema::label($k);
        $text = function (string $k, int $max = 255) use ($raw): ?string {
            $v = $raw[$k] ?? null;
            if ($v === null) {
                return null;
            }
            $s = trim(preg_replace('/\s+/u', ' ', is_float($v) && floor($v) == $v ? (string) (int) $v : (string) $v));

            return $s === '' ? null : mb_substr($s, 0, $max);
        };
        $number = function (string $k) use ($raw, &$errors, $f): ?float {
            $v = $raw[$k] ?? null;
            if ($v === null || trim((string) $v) === '') {
                return null;
            }
            $n = self::toNumber($v);
            if ($n === null) {
                $errors[] = __('messages.admin.import.err.number', ['field' => $f($k), 'value' => (string) $v]);
            }

            return $n;
        };
        $bool = function (string $k) use ($raw, &$errors, $f): ?bool {
            $v = $raw[$k] ?? null;
            if ($v === null || trim((string) $v) === '') {
                return null;
            }
            $b = self::toBool($v);
            if ($b === null) {
                $errors[] = __('messages.admin.import.err.bool', ['field' => $f($k), 'value' => (string) $v]);
            }

            return $b;
        };

        // type
        $type = Product::TYPE_TIRE;
        if (($t = $text('type')) !== null) {
            $type = self::toType($t);
            if (! $type) {
                $errors[] = __('messages.admin.import.err.type', ['value' => $t]);
                $type = Product::TYPE_TIRE;
            }
        }
        $isTire = $type === Product::TYPE_TIRE;

        // required text columns
        $brand = $text('brand', 120);
        $pattern = $text('pattern');
        $origin = $text('origin', 60);
        foreach (['brand' => $brand, 'pattern' => $pattern, 'origin' => $origin] as $k => $v) {
            if ($v === null) {
                $errors[] = __('messages.admin.import.err.required', ['field' => $f($k)]);
            }
        }

        // year
        $year = null;
        if (($y = $number('year')) === null) {
            if (($raw['year'] ?? null) === null || trim((string) $raw['year']) === '') {
                $errors[] = __('messages.admin.import.err.required', ['field' => $f('year')]);
            }
        } elseif ($y != (int) $y || $y < 1990 || $y > (int) date('Y') + 1) {
            $errors[] = __('messages.admin.import.err.year', ['value' => (string) $raw['year']]);
        } else {
            $year = (int) $y;
        }

        // price
        $price = $number('price');
        if ($price === null) {
            if (($raw['price'] ?? null) === null || trim((string) $raw['price']) === '') {
                $errors[] = __('messages.admin.import.err.required', ['field' => $f('price')]);
            }
        } elseif ($price < \App\Models\Product::MIN_PRICE) {
            $errors[] = __('messages.admin.import.err.price');
        }
        $sale = $number('sale_price');
        if ($sale !== null && $price !== null && $sale >= $price) {
            $errors[] = __('messages.admin.import.err.sale_price');
        }

        // tire size (the cell may also carry "112T": load index + speed rating)
        $spec = ['width' => null, 'aspect_ratio' => null, 'rim_diameter' => null, 'load_index' => null, 'speed_rating' => null, 'usage_type' => null, 'runflat' => null];
        $battery = ['voltage' => null, 'ampere_hour' => null, 'cca' => null, 'battery_type' => null, 'terminal_position' => null, 'size_code' => null];
        if ($isTire) {
            $sizeText = $text('size');
            if ($sizeText === null) {
                $errors[] = __('messages.admin.import.err.required', ['field' => $f('size')]);
            } elseif (! ($parsed = SizeParser::parse($sizeText))) {
                $errors[] = __('messages.admin.import.err.size', ['value' => $sizeText]);
            } else {
                $spec = array_merge($spec, $parsed);
                if (preg_match('/\b(\d{2,3})\s*([A-Za-z]{1,2})\b\s*$/', $sizeText, $m)) {
                    $spec['load_index'] = (int) $m[1];
                    $spec['speed_rating'] = strtoupper($m[2]);
                }
            }
            if (($li = $text('load_index', 10)) !== null) {
                if (preg_match('/^(\d{2,3})\s*([A-Za-z]{1,2})?$/', $li, $m)) {
                    $spec['load_index'] = (int) $m[1];
                    if (! empty($m[2])) {
                        $spec['speed_rating'] = strtoupper($m[2]);
                    }
                } else {
                    $errors[] = __('messages.admin.import.err.load', ['value' => $li]);
                }
            }
            if (($sr = $text('speed_rating', 5)) !== null) {
                if (preg_match('/^[A-Za-z]{1,2}$/', $sr)) {
                    $spec['speed_rating'] = strtoupper($sr);
                } else {
                    $errors[] = __('messages.admin.import.err.speed', ['value' => $sr]);
                }
            }
            if (($u = $text('usage_type', 30)) !== null) {
                $spec['usage_type'] = self::toUsage($u);
                if (! $spec['usage_type']) {
                    $errors[] = __('messages.admin.import.err.usage', ['value' => $u]);
                }
            }
            $spec['runflat'] = $bool('runflat');
        } else {
            $ah = $number('ampere_hour');
            if ($ah === null) {
                $errors[] = __('messages.admin.import.err.required', ['field' => $f('ampere_hour')]);
            }
            $battery = [
                'voltage' => ($v = $number('voltage')) !== null ? (int) $v : null,
                'ampere_hour' => $ah !== null ? (int) $ah : null,
                'cca' => ($c = $number('cca')) !== null ? (int) $c : null,
                'battery_type' => $text('battery_type', 60),
                'terminal_position' => $text('terminal_position', 30),
                'size_code' => $text('size_code', 30),
            ];
        }

        // numbers
        $int = fn (string $k) => ($n = $number($k)) !== null ? max(0, (int) $n) : null;
        $rating = $number('expert_rating');
        if ($rating !== null && ($rating < 0 || $rating > 5)) {
            $errors[] = __('messages.admin.import.err.rating');
            $rating = null;
        }

        // badges
        $badges = null;
        if (($b = $text('badges', 200)) !== null) {
            $badges = [];
            foreach (preg_split('/[,;،\n]+/u', $b, -1, PREG_SPLIT_NO_EMPTY) as $token) {
                $key = self::toBadge($token);
                $key ? $badges[] = $key : $warnings[] = __('messages.admin.import.warn.badge', ['value' => trim($token)]);
            }
            $badges = array_values(array_unique($badges));
        }

        // names / sku
        $sizeLabel = $isTire && $spec['width'] ? "{$spec['width']}/{$spec['aspect_ratio']}R{$spec['rim_diameter']}" : ($battery['ampere_hour'] ? $battery['ampere_hour'] . 'Ah' : '');
        $auto = trim(implode(' ', array_filter([$brand, $pattern, $sizeLabel])));
        $sku = $text('sku', 200);
        if ($sku === null && $brand && $pattern && $year) {
            $sku = self::makeSku($brand, $pattern, $isTire ? $spec : null, $battery, $year);
        }
        if ($sku !== null && mb_strlen($sku) > 80) {
            $errors[] = __('messages.admin.import.err.sku_long');
        }

        $data = [
            'type' => $type, 'sku' => $sku, 'brand' => $brand, 'pattern' => $pattern, 'origin' => $origin, 'year' => $year, 'price' => $price,
            'category' => $text('category', 120), 'sale_price' => $sale, 'cost' => $number('cost'),
            'stock' => $int('stock'), 'low_stock' => $int('low_stock'),
            'warranty_manufacturer' => $int('warranty_manufacturer'), 'warranty_agency' => $int('warranty_agency'),
            'expert_rating' => $rating, 'virtual_sales' => $int('virtual_sales'), 'virtual_views' => $int('virtual_views'), 'sort_order' => $int('sort_order'),
            'is_featured' => $bool('is_featured'), 'is_active' => $bool('is_active'),
            'badges' => $badges, 'spec' => $spec, 'battery' => $battery, 'default_stock' => $defaultStock,
            'texts' => [
                'ar' => ['name' => $text('name_ar') ?? $auto, 'short_description' => $text('short_description_ar', 500), 'description' => $text('description_ar', 5000), 'usage_notes' => $text('usage_notes_ar', 1000), 'pattern_name' => $pattern],
                'en' => ['name' => $text('name_en') ?? $auto, 'short_description' => $text('short_description_en', 500), 'description' => $text('description_en', 5000), 'usage_notes' => $text('usage_notes_en', 1000), 'pattern_name' => $pattern],
            ],
            'name_given' => ['ar' => $text('name_ar') !== null, 'en' => $text('name_en') !== null],
        ];

        return [$data, array_values(array_unique($errors)), $warnings];
    }

    // ── applying ─────────────────────────────────────────────────────────────

    /**
     * Writes every create/update row of the plan; a failing row is reported and does not stop the others.
     *
     * @return array{created: int, updated: int, skipped: int, failed: array<int, string>, new: array<string,int>}
     */
    public function apply(array $plan): array
    {
        $ctx = $this->lookups();
        $ctx['new'] = ['brands' => 0, 'categories' => 0, 'options' => 0, 'sizes' => 0];
        $ctx['touchedOptionTypes'] = [];
        $result = ['created' => 0, 'updated' => 0, 'skipped' => 0, 'failed' => [], 'new' => []];

        foreach ($plan['rows'] as $n => $r) {
            if ($r['action'] === 'skip') {
                $result['skipped']++;
                continue;
            }
            if (! in_array($r['action'], ['create', 'update'], true)) {
                continue;
            }
            try {
                // by reference: rows share the brand/category/option cache so the same new brand is created only once
                DB::transaction(function () use ($r, &$ctx) {
                    $this->writeRow($r, $ctx);
                });
                $r['action'] === 'create' ? $result['created']++ : $result['updated']++;
            } catch (\Throwable $e) {
                Log::warning('product import row failed', ['row' => $n, 'sku' => $r['sku'], 'error' => $e->getMessage()]);
                $result['failed'][$n] = __('messages.admin.import.err.failed');
            }
        }
        $this->resequenceNumericOptions($ctx['touchedOptionTypes']);
        $result['new'] = $ctx['new'];

        return $result;
    }

    private function writeRow(array $r, array &$ctx): void
    {
        $d = $r['data'];
        $isCreate = $r['action'] === 'create';
        $brand = $this->brand($d, $ctx);
        $category = $d['category'] ? $this->category($d['category'], $d['type'], $ctx) : null;

        $product = $isCreate ? new Product() : Product::with(['translations', 'tireSpec', 'batterySpec'])->findOrFail($r['product_id']);
        $attrs = array_filter([
            'brand_id' => $brand->id,
            'category_id' => $category?->id,
            'price' => $d['price'], 'sale_price' => $d['sale_price'], 'cost' => $d['cost'],
            'stock' => $d['stock'], 'low_stock_threshold' => $d['low_stock'],
            'manufacture_year' => $d['year'],
            'manufacturer_warranty_months' => $d['warranty_manufacturer'], 'agency_warranty_months' => $d['warranty_agency'],
            'expert_rating' => $d['expert_rating'], 'virtual_sales_count' => $d['virtual_sales'], 'virtual_views_count' => $d['virtual_views'],
            'sort_order' => $d['sort_order'], 'is_featured' => $d['is_featured'], 'is_active' => $d['is_active'],
        ], fn ($v) => $v !== null);
        if ($isCreate) {
            $attrs += ['type' => $d['type'], 'sku' => $r['sku'], 'stock' => $d['default_stock'], 'low_stock_threshold' => 5, 'is_active' => true, 'is_featured' => false, 'sort_order' => 0];
        }
        $product->fill($attrs)->save();

        foreach ($d['texts'] as $loc => $t) {
            $tr = $product->translateOrNew($loc);
            foreach ($t as $field => $value) {
                // updating: keep the current name unless a name was typed in the sheet; optional texts only when filled
                if ($value === null || (! $isCreate && $field === 'name' && ! $d['name_given'][$loc])) {
                    continue;
                }
                $tr->{$field} = $value;
            }
        }
        $product->save();

        if ($d['type'] === Product::TYPE_TIRE) {
            foreach (['width', 'aspect_ratio', 'rim_diameter'] as $k) {
                $this->option($k, (string) $d['spec'][$k], $ctx);
            }
            foreach (['load_index', 'speed_rating'] as $k) {
                if ($d['spec'][$k] !== null) {
                    $this->option($k, (string) $d['spec'][$k], $ctx);
                }
            }
            $size = ['width' => $d['spec']['width'], 'aspect_ratio' => $d['spec']['aspect_ratio'], 'rim_diameter' => $d['spec']['rim_diameter']];
            $key = implode('/', $size);
            if (! isset($ctx['sizes'][$key])) {
                TireSize::firstOrCreate($size, ['is_active' => true]);
                $ctx['sizes'][$key] = true;
                $ctx['new']['sizes']++;
            }
            $values = array_filter($d['spec'], fn ($v) => $v !== null);
            $product->tireSpec()->updateOrCreate([], $values);
        } else {
            $product->batterySpec()->updateOrCreate([], array_filter($d['battery'], fn ($v) => $v !== null) + ($isCreate ? ['voltage' => 12] : []));
        }

        if ($d['badges'] !== null) {
            $product->badges()->delete();
            foreach ($d['badges'] as $badge) {
                ProductBadge::create(['product_id' => $product->id, 'badge' => $badge]);
            }
        }
    }

    private function brand(array $d, array &$ctx): Brand
    {
        $key = ProductImportSchema::normalize($d['brand']);
        if ($brand = $ctx['brands'][$key] ?? null) {
            if (! $brand->country && $d['origin']) {
                $brand->update(['country' => $d['origin']]); // origin is stored on the brand (the website's origin filter reads it)
            }

            return $brand;
        }
        $brand = new Brand(['slug' => $this->uniqueSlug(Brand::class, $d['brand'], 'brand'), 'country' => $d['origin'], 'is_active' => true, 'sort_order' => (int) Brand::withoutGlobalScopes()->max('sort_order') + 1]);
        $brand->save();
        foreach (['ar', 'en'] as $loc) {
            $brand->translateOrNew($loc)->name = $d['brand'];
        }
        $brand->save();
        $ctx['brands'][$key] = $brand;
        $ctx['new']['brands']++;

        return $brand;
    }

    private function category(string $name, string $type, array &$ctx): Category
    {
        $key = $type . '|' . ProductImportSchema::normalize($name);
        if ($c = $ctx['categories'][$key] ?? null) {
            return $c;
        }
        $c = new Category(['slug' => $this->uniqueSlug(Category::class, $name, 'category'), 'product_type' => $type, 'is_active' => true, 'sort_order' => (int) Category::withoutGlobalScopes()->max('sort_order') + 1]);
        $c->save();
        foreach (['ar', 'en'] as $loc) {
            $c->translateOrNew($loc)->name = $name;
        }
        $c->save();
        $ctx['categories'][$key] = $c;
        $ctx['new']['categories']++;

        return $c;
    }

    private function option(string $type, string $value, array &$ctx): void
    {
        if (isset($ctx['options'][$type][$value])) {
            return;
        }
        $o = TireSpecOption::create(['type' => $type, 'value' => $value, 'is_active' => true, 'sort_order' => (int) TireSpecOption::ofType($type)->max('sort_order') + 1]);
        $ctx['options'][$type][$value] = $o;
        $ctx['new']['options']++;
        $ctx['touchedOptionTypes'][$type] = true;
    }

    /** Numeric lists stay in ascending order after the import added values in the middle. */
    private function resequenceNumericOptions(array $touched): void
    {
        foreach (array_keys($touched) as $type) {
            if ($type === 'speed_rating') {
                continue;
            }
            TireSpecOption::ofType($type)->get()->sortBy(fn ($o) => (float) $o->value)->values()
                ->each(fn ($o, $i) => $o->sort_order === $i ?: $o->update(['sort_order' => $i]));
        }
    }

    private function uniqueSlug(string $model, string $name, string $fallback): string
    {
        $base = Str::slug($name) ?: $fallback;
        $slug = $base;
        for ($i = 2; $model::withoutGlobalScopes()->where('slug', $slug)->exists(); $i++) {
            $slug = "$base-$i";
        }

        return $slug;
    }

    // ── value parsers ────────────────────────────────────────────────────────

    public static function digits(string $s): string
    {
        return strtr($s, ['٠' => '0', '١' => '1', '٢' => '2', '٣' => '3', '٤' => '4', '٥' => '5', '٦' => '6', '٧' => '7', '٨' => '8', '٩' => '9',
            '۰' => '0', '۱' => '1', '۲' => '2', '۳' => '3', '۴' => '4', '۵' => '5', '۶' => '6', '۷' => '7', '۸' => '8', '۹' => '9', '٫' => '.', '٬' => ',']);
    }

    /** "200,000", "٢٠٠٬٠٠٠", "200000 IQD", 200000.0 → float; null when not a number. */
    public static function toNumber(mixed $v): ?float
    {
        if (is_int($v) || is_float($v)) {
            return (float) $v;
        }
        $s = self::digits(trim((string) $v));
        $s = preg_replace('/(iqd|usd|د\.?\s?ع\.?|دينار|\$)/iu', '', $s);
        $s = str_replace([',', ' ', "\u{00A0}"], '', $s);

        return preg_match('/^-?\d+(\.\d+)?$/', $s) ? (float) $s : null;
    }

    public static function toBool(mixed $v): ?bool
    {
        if (is_bool($v)) {
            return $v;
        }
        $s = ProductImportSchema::normalize(self::digits((string) $v));

        return match (true) {
            in_array($s, ['1', 'yes', 'y', 'true', 'نعم', 'ايوه', 'اي', 'صح', 'مفعل', 'فعال'], true) => true,
            in_array($s, ['0', 'no', 'n', 'false', 'لا', 'خطا', 'غيرمفعل', 'معطل'], true) => false,
            default => null,
        };
    }

    public static function toType(string $v): ?string
    {
        $s = ProductImportSchema::normalize($v);

        return match (true) {
            in_array($s, ['tire', 'tires', 'tyre', 'tyres', 'اطار', 'اطارات', 'كفر', 'كفرات'], true) => Product::TYPE_TIRE,
            in_array($s, ['battery', 'batteries', 'بطاريه', 'بطاريات'], true) => Product::TYPE_BATTERY,
            default => null,
        };
    }

    public static function toUsage(string $v): ?string
    {
        $s = ProductImportSchema::normalize($v);

        return match (true) {
            in_array($s, ['summer', 'صيفي'], true) => 'summer',
            in_array($s, ['winter', 'شتوي'], true) => 'winter',
            in_array($s, ['allseason', 'جميعالفصول', 'كلالفصول', 'كلالمواسم', 'جميعالمواسم'], true) => 'all_season',
            in_array($s, ['offroad', 'طرقوعره', 'اوفرود'], true) => 'off_road',
            default => null,
        };
    }

    public static function toBadge(string $v): ?string
    {
        $s = ProductImportSchema::normalize($v);

        return match (true) {
            in_array($s, ['bestseller', 'الاكثرمبيعا', 'الاكثرمبيعاً'], true) => Product::BADGE_BEST_SELLER,
            in_array($s, ['bestchoice', 'الافضلاختيارا', 'الافضل'], true) => Product::BADGE_BEST_CHOICE,
            in_array($s, ['specialoffer', 'عرضخاص', 'عرض'], true) => Product::BADGE_SPECIAL_OFFER,
            in_array($s, ['new', 'جديد'], true) => Product::BADGE_NEW,
            default => null,
        };
    }

    /** Stable SKU: brand-pattern-size-year; non-latin names get a short hash so two Arabic patterns never collide. */
    public static function makeSku(string $brand, string $pattern, ?array $spec, array $battery, int $year): string
    {
        $ascii = fn (string $s) => trim(preg_replace('/[^A-Za-z0-9]+/', '-', $s), '-');
        $parts = array_filter([$ascii($brand), $ascii($pattern)]);
        if (preg_match('/[^\x20-\x7E]/', $brand . $pattern) || ! $parts) {
            $parts[] = strtoupper(substr(md5(ProductImportSchema::normalize($brand) . '|' . ProductImportSchema::normalize($pattern)), 0, 6));
        }
        if ($spec && $spec['width']) {
            array_push($parts, $spec['width'], $spec['aspect_ratio'], 'R' . $spec['rim_diameter']);
        } elseif (! empty($battery['ampere_hour'])) {
            $parts[] = $battery['ampere_hour'] . 'AH';
            if (! empty($battery['size_code'])) {
                $parts[] = $ascii($battery['size_code']);
            }
        }
        $parts[] = $year;

        return mb_substr(strtoupper(implode('-', $parts)), 0, 120);
    }
}
