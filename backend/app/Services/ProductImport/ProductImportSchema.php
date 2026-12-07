<?php

namespace App\Services\ProductImport;

use App\Models\Product;

/**
 * Columns of the product import sheet. The same definition drives the downloadable template, its guide sheet
 * and the header matching of uploaded files, so they can never drift apart. Labels/descriptions live in
 * the lang files (messages.admin.import.columns.KEY.label / .desc).
 */
class ProductImportSchema
{
    public const MAX_ROWS = 2000;
    public const MAX_KB = 5120;

    /**
     * key => [required: true | 'tire' | 'battery' | false, example: value shown only for required columns].
     * Order = order of the columns in the template; the first six match the client's own sheet.
     *
     * @return array<string, array{required: bool|string, kind: string}>
     */
    public static function columns(): array
    {
        return [
            // required for every product (same order as the client's sheet)
            'brand' => ['required' => true, 'kind' => 'text'],
            'pattern' => ['required' => true, 'kind' => 'text'],
            'size' => ['required' => 'tire', 'kind' => 'text'],
            'origin' => ['required' => true, 'kind' => 'text'],
            'year' => ['required' => true, 'kind' => 'int'],
            'price' => ['required' => true, 'kind' => 'money'],
            // optional
            'type' => ['required' => false, 'kind' => 'type'],
            'sku' => ['required' => false, 'kind' => 'text'],
            'category' => ['required' => false, 'kind' => 'text'],
            'name_ar' => ['required' => false, 'kind' => 'text'],
            'name_en' => ['required' => false, 'kind' => 'text'],
            'sale_price' => ['required' => false, 'kind' => 'money'],
            'cost' => ['required' => false, 'kind' => 'money'],
            'stock' => ['required' => false, 'kind' => 'int'],
            'low_stock' => ['required' => false, 'kind' => 'int'],
            'warranty_manufacturer' => ['required' => false, 'kind' => 'int'],
            'warranty_agency' => ['required' => false, 'kind' => 'int'],
            'load_index' => ['required' => false, 'kind' => 'text'],
            'speed_rating' => ['required' => false, 'kind' => 'text'],
            'usage_type' => ['required' => false, 'kind' => 'usage'],
            'runflat' => ['required' => false, 'kind' => 'bool'],
            'voltage' => ['required' => false, 'kind' => 'int'],
            'ampere_hour' => ['required' => 'battery', 'kind' => 'int'],
            'cca' => ['required' => false, 'kind' => 'int'],
            'battery_type' => ['required' => false, 'kind' => 'text'],
            'terminal_position' => ['required' => false, 'kind' => 'text'],
            'size_code' => ['required' => false, 'kind' => 'text'],
            'short_description_ar' => ['required' => false, 'kind' => 'text'],
            'short_description_en' => ['required' => false, 'kind' => 'text'],
            'description_ar' => ['required' => false, 'kind' => 'text'],
            'description_en' => ['required' => false, 'kind' => 'text'],
            'usage_notes_ar' => ['required' => false, 'kind' => 'text'],
            'usage_notes_en' => ['required' => false, 'kind' => 'text'],
            'badges' => ['required' => false, 'kind' => 'badges'],
            'expert_rating' => ['required' => false, 'kind' => 'decimal'],
            'virtual_sales' => ['required' => false, 'kind' => 'int'],
            'virtual_views' => ['required' => false, 'kind' => 'int'],
            'sort_order' => ['required' => false, 'kind' => 'int'],
            'is_featured' => ['required' => false, 'kind' => 'bool'],
            'is_active' => ['required' => false, 'kind' => 'bool'],
        ];
    }

    /** Columns that must be present in the file's header row (conditional ones depend on each row's type). */
    public static function requiredKeys(): array
    {
        return array_keys(array_filter(self::columns(), fn ($c) => $c['required'] === true));
    }

    /** The client's three sample rows; only required columns are filled in the downloadable example. */
    public static function exampleRows(): array
    {
        return [
            ['brand' => 'DUNLOP', 'pattern' => 'PT5', 'size' => '265/65R17', 'origin' => 'اليابان', 'year' => 2026, 'price' => 200000],
            ['brand' => 'SAILUN', 'pattern' => 'SV57', 'size' => '225/65R17', 'origin' => 'الصين', 'year' => 2026, 'price' => 95000],
            ['brand' => 'DUNLOP', 'pattern' => 'AT5', 'size' => '285/60R18', 'origin' => 'اليابان', 'year' => 2026, 'price' => 250000],
        ];
    }

    public static function label(string $key, ?string $locale = null): string
    {
        return __("messages.admin.import.columns.$key.label", [], $locale);
    }

    public static function description(string $key, ?string $locale = null): string
    {
        return __("messages.admin.import.columns.$key.desc", [], $locale);
    }

    /** Normalises a header cell so "الماركة *", "Brand", "brand_" and "العلامة التجارية" all match. */
    public static function normalize(?string $s): string
    {
        $s = (string) $s;
        $s = preg_replace('/\(.*?\)|\*|[_\-\s\.:،,\/]+/u', '', $s);
        $s = strtr($s, ['أ' => 'ا', 'إ' => 'ا', 'آ' => 'ا', 'ى' => 'ي', 'ة' => 'ه', 'ؤ' => 'و', 'ئ' => 'ي']);

        return mb_strtolower($s);
    }

    /** normalized header text => column key (labels in both languages, the key itself and common synonyms). */
    public static function headerMap(): array
    {
        $map = [];
        foreach (array_keys(self::columns()) as $key) {
            $map[self::normalize($key)] = $key;
            foreach (['ar', 'en'] as $loc) {
                $map[self::normalize(self::label($key, $loc))] = $key;
            }
        }
        $synonyms = [
            'brand' => ['العلامةالتجارية', 'البراند', 'الشركة', 'Make', 'Manufacturer'],
            'pattern' => ['النقشه', 'الموديل', 'Tread', 'Model'],
            'size' => ['المقاس', 'الحجم', 'مقاسالاطار', 'Tiresize'],
            'origin' => ['بلدالمنشا', 'الدوله', 'بلدالصنع', 'Country', 'Madein'],
            'year' => ['سنهالانتاج', 'سنهالصنع', 'الانتاج', 'Productionyear', 'Manufactureyear', 'Dot'],
            'price' => ['سعرالبيع', 'Unitprice', 'Sellingprice'],
            'stock' => ['الكميه', 'الكمية', 'Quantity', 'Qty'],
            'category' => ['الفئه', 'القسم', 'Categoryname'],
            'sale_price' => ['سعرالتخفيض', 'سعرالعرض', 'Discountprice', 'Saleprice'],
            'type' => ['نوعالمنتج', 'Producttype'],
        ];
        foreach ($synonyms as $key => $list) {
            foreach ($list as $s) {
                $map[self::normalize($s)] ??= $key;
            }
        }

        return $map;
    }

    public static function types(): array
    {
        return [Product::TYPE_TIRE, Product::TYPE_BATTERY];
    }
}
