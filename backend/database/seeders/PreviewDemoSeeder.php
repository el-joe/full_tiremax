<?php

namespace Database\Seeders;

use App\Models\Brand;
use App\Models\Governorate;
use App\Models\Offer;
use App\Models\Order;
use App\Models\Product;
use App\Models\Review;
use App\Models\Service;
use App\Models\Setting;
use App\Support\ImageStore;
use App\Support\Phone;
use Illuminate\Database\Seeder;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * Preview examples the client asked for on 2026-12-25 (TireMax-UI-Final.pdf): product media, a long description, every kind of
 * customer experience, a sold-out size, a product without a price, the add-on photo, a coupon, a service film and an order
 * whose thank-you page opens by link. Opt-in: php artisan db:seed --class=PreviewDemoSeeder
 * Safe to run again. It only fills what is empty on real products and never changes their price or stock.
 */
class PreviewDemoSeeder extends Seeder
{
    public const COUPON = 'DEMO10';
    public const ORDER = 'TM-DEMO-1001';
    public const PHONE = '07700000000';

    public function run(): void
    {
        $ep150 = $this->tyre('%EP150%', 'DEMO-BRS-EP150-175-70-14', 'bridgestone', ['بريدجستون', 'Bridgestone'], 'ECOPIA EP150', [175, 70, 14, '84', 'H'],
            ['price' => 92500, 'sale_price' => 85000, 'stock' => 20, 'agency_warranty_months' => 36]);
        $lx2 = $this->tyre('%LX2%', 'CNT-CCLX2-265-65-17', 'continental', ['كونتيننتال', 'Continental'], 'كروس كونتاكت LX2', [265, 65, 17, '112', 'H'],
            ['price' => 105000, 'stock' => 20, 'agency_warranty_months' => 36]);
        $soldOut = $this->tyre('%c521%', 'DEMO-NXN-C521-205-55-16', 'nexen', ['نكسن', 'Nexen'], 'c521', [205, 55, 16, '94', 'V'],
            ['price' => 65000, 'sale_price' => 62500, 'stock' => 0, 'agency_warranty_months' => 22]);
        // always a demo row: a real product never loses its price for the sake of an example
        $unpriced = $this->tyre(null, 'DEMO-NXN-RH5-265-60-18', 'nexen', ['نكسن', 'Nexen'], 'روديان HTX RH5 (مثال بدون سعر)', [265, 60, 18, '110', 'H'],
            ['price' => 0, 'stock' => 8, 'agency_warranty_months' => 24]);

        $this->media($ep150);
        $this->describe($lx2);
        $this->reviews($lx2);
        $gauge = $this->gauge();
        $this->coupon();
        $this->service();
        $order = $this->order($lx2, $gauge);
        Cache::flush(); // public settings (add-on photo) are cached for a minute

        $this->command?->table(['Example', 'Path'], [
            ['Photos + film in the gallery', "/store/{$ep150->id}"],
            ['Long description + customer experiences', "/store/{$lx2->id}"],
            ['Sold out with same-size alternatives', "/store/{$soldOut->id}"],
            ['In stock without a price', "/store/{$unpriced->id}"],
            ['Coupon', self::COUPON],
            ['Service detail', '/services/tire-installation'],
            ['Thank-you page', '/checkout/confirm/' . $order->reference . '?phone=' . self::PHONE],
        ]);
    }

    /** An existing product matched by name (or by the SKU), else a demo row. Returns it untouched when it exists. */
    private function tyre(?string $like, string $sku, string $brandSlug, array $brandName, string $name, array $spec, array $core): Product
    {
        // the live catalogue often keeps the model in the pattern name ("بريدجستون" + "ECOPIA EP150"), so both are searched, in this size
        $found = Product::where('sku', $sku)->first()
            ?? ($like ? Product::where('type', Product::TYPE_TIRE)
                ->where(fn ($q) => $q->whereTranslationLike('name', $like)->orWhereTranslationLike('pattern_name', $like))
                ->whereHas('tireSpec', fn ($q) => $q->where(['width' => $spec[0], 'aspect_ratio' => $spec[1], 'rim_diameter' => $spec[2]]))
                ->orderByDesc('stock')->first() : null);
        if ($found) {
            return $found;
        }
        $brand = Brand::firstOrCreate(['slug' => $brandSlug], ['is_active' => true, 'ar' => ['name' => $brandName[0]], 'en' => ['name' => $brandName[1]]]);
        $product = Product::create($core + [
            'sku' => $sku, 'type' => Product::TYPE_TIRE, 'brand_id' => $brand->id, 'is_active' => true,
            'ar' => ['name' => "{$brandName[0]} {$name}", 'pattern_name' => $name],
            'en' => ['name' => "{$brandName[1]} {$name}", 'pattern_name' => $name],
        ]);
        $product->tireSpec()->create(['width' => $spec[0], 'aspect_ratio' => $spec[1], 'rim_diameter' => $spec[2], 'load_index' => $spec[3], 'speed_rating' => $spec[4]]);

        return $product;
    }

    private function asset(string $file): UploadedFile
    {
        return new UploadedFile(__DIR__ . "/assets/demo/{$file}", $file, null, null, true);
    }

    private function image(string $file, string $dir, int $width = 1600): string
    {
        return ImageStore::put($this->asset($file), $dir, $width);
    }

    /** Films are stored as they are, like the admin upload does. */
    private function film(string $file, string $dir): string
    {
        $path = "{$dir}/" . Str::uuid() . '.mp4';
        Storage::disk('public')->put($path, file_get_contents(__DIR__ . "/assets/demo/{$file}"));

        return $path;
    }

    /** Three photos and a film, only where the product has fewer than three photos / no film. */
    private function media(Product $p): void
    {
        $have = $p->images()->count();
        foreach (array_slice(['ep150-1.jpg', 'ep150-2.jpg', 'ep150-3.jpg'], $have) as $i => $file) {
            $p->images()->create(['path' => $this->image($file, 'products'), 'is_primary' => $have + $i === 0, 'sort_order' => $have + $i]);
        }
        if (!$p->video) {
            $p->update(['video' => $this->film('product.mp4', 'products/video'), 'video_poster' => $this->image('product-poster.jpg', 'products/video', 1280)]);
        }
    }

    /** Two headings, short paragraphs and a few points ("## " = heading, "- " = point). Skipped when a long description exists. */
    private function describe(Product $p): void
    {
        $text = [
            'ar' => "إطار SUV لجميع التضاريس، مصمم للمشاوير اليومية داخل المدينة والطرق السريعة مع قدرة على الطرق غير المعبدة الخفيفة.\n\n"
                . "## راحة وهدوء بالمشاوير اليومية\nنقشة المداس توزع الضغط على سطح الإطار بشكل متساو، فيقل الصوت داخل المقصورة ويبقى التوجيه ثابت على السرعات العالية.\n\n"
                . "- صوت منخفض على الأسفلت\n- ثبات بالمنعطفات وعلى الطريق المبلل\n- عمر مداس طويل مع توزيع متساو للتآكل\n\n"
                . "## مناسب لأجواء العراق\nمركب المطاط يتحمل حرارة الصيف العالية، والأخاديد العريضة تصرف الماء بسرعة بموسم المطر.\n\n"
                . "- يتحمل الحرارة العالية\n- تصريف ماء سريع يقلل الانزلاق\n- مناسب للطرق المعبدة والترابية الخفيفة",
            'en' => "An all-terrain SUV tyre for daily city and highway driving that also copes with light unpaved roads.\n\n"
                . "## Quiet and comfortable every day\nThe tread pattern spreads pressure evenly across the tyre, which lowers cabin noise and keeps steering steady at speed.\n\n"
                . "- Low noise on tarmac\n- Stable in corners and on wet roads\n- Long tread life with even wear\n\n"
                . "## Made for Iraq's weather\nThe rubber compound handles high summer heat, and the wide grooves clear water quickly in the rainy season.\n\n"
                . "- Handles high temperatures\n- Fast water evacuation reduces slipping\n- Suits paved roads and light dirt tracks",
        ];
        foreach ($text as $locale => $body) {
            $tr = $p->translateOrNew($locale);
            // a one-line description is the gap the client pointed at; a real long one is kept
            if (!str_contains((string) $tr->description, "\n")) {
                $tr->description = $body;
            }
        }
        $p->save();
    }

    /** One of each kind (two chat screenshots), approved, under demo names. */
    private function reviews(Product $p): void
    {
        $rows = [
            ['علي حسن', 'text', 5, 'ركبت أربع إطارات قبل شهر. الصوت أقل من القديمة والثبات على الطريق السريع ممتاز. التوصيل وصل ثاني يوم.', null, null],
            ['عمر', 'chat', 5, 'محادثة بعد الاستلام', 'chat1.png', null],
            ['مصطفى', 'chat', 5, 'محادثة بعد التركيب بالفرع', 'chat2.png', null],
            ['حسين كريم', 'photo', 5, 'بعد التركيب بالفرع', 'review-photo.jpg', null],
            ['سجاد', 'video', 5, 'تجربة الإطار بعد أسبوع', 'review.mp4', 'review-poster.jpg'],
        ];
        foreach ($rows as [$author, $kind, $rating, $comment, $media, $poster]) {
            if (Review::where(['product_id' => $p->id, 'author_name' => $author, 'kind' => $kind])->exists()) {
                continue;
            }
            Review::create([
                'product_id' => $p->id, 'type' => 'product', 'author_name' => $author, 'kind' => $kind, 'rating' => $rating, 'comment' => $comment, 'is_approved' => true,
                'media' => $media ? ($kind === 'video' ? $this->film($media, 'reviews') : $this->image($media, 'reviews')) : null,
                'poster' => $poster ? $this->image($poster, 'reviews', 1280) : null,
            ]);
        }
    }

    /** The pressure-gauge add-on: created and linked when the store has none, and given a photo so it shows clearly beside the quantity. */
    private function gauge(): Product
    {
        $setting = Setting::where('key', 'addon_product_id')->firstOrFail(); // created by the 2026_12_19 migration
        $gauge = Product::find((int) Setting::getValue('checkout', 'addon_product_id'));
        if (!$gauge) {
            // products need a brand; this one is inactive so it never shows in the brand filters
            $brand = Brand::firstOrCreate(['slug' => 'tiremax-accessories'], ['is_active' => false, 'ar' => ['name' => 'تاير ماكس'], 'en' => ['name' => 'TireMax']]);
            $gauge = Product::withTrashed()->firstOrCreate(['sku' => 'ACC-GAUGE-01'], [
                'type' => Product::TYPE_ACCESSORY, 'brand_id' => $brand->id, 'price' => 12000, 'stock' => 50, 'is_active' => true,
                'ar' => ['name' => 'مقياس ضغط رقمي', 'short_description' => 'مقياس رقمي لضغط الإطارات'],
                'en' => ['name' => 'Digital pressure gauge', 'short_description' => 'Digital tyre pressure gauge'],
            ]);
            foreach (['ar', 'en'] as $locale) {
                $setting->translateOrNew($locale)->value = (string) $gauge->id;
            }
            $setting->save();
        }
        if (!$gauge->images()->exists()) {
            $gauge->images()->create(['path' => $this->image('gauge.jpg', 'products'), 'is_primary' => true, 'sort_order' => 0]);
        }

        return $gauge;
    }

    private function coupon(): Offer
    {
        return Offer::firstOrCreate(['code' => self::COUPON], [
            'discount_type' => 'percent', 'discount_value' => 10, 'min_subtotal' => 0, 'is_active' => true,
            'ar' => ['title' => 'كوبون تجريبي 10%', 'description' => 'للمعاينة فقط.'],
            'en' => ['title' => 'Demo coupon 10%', 'description' => 'Preview only.'],
        ]);
    }

    /** Tyre fitting: a film and a second question, so the order of intro / film / questions can be reviewed. */
    private function service(): void
    {
        $service = Service::where('slug', 'tire-installation')->first();
        if (!$service) {
            return;
        }
        if (!$service->video) {
            $service->video = $this->film('service.mp4', 'services/video');
            $service->video_poster = $this->image('service-poster.jpg', 'services/video', 1280);
        }
        $second = [
            'ar' => ['question' => 'شكد ياخذ تركيب أربع إطارات؟', 'answer' => 'حوالي 30 دقيقة لأربع إطارات مع ضبط ضغط الهواء. احجز موعدك حتى ما تنتظر.'],
            'en' => ['question' => 'How long does fitting four tyres take?', 'answer' => 'About 30 minutes for four tyres including setting the air pressure. Book a slot so you do not wait.'],
        ];
        foreach ($second as $locale => $faq) {
            $tr = $service->translateOrNew($locale);
            $faqs = $tr->faqs ?? [];
            if (count($faqs) < 2) {
                $tr->faqs = [...$faqs, $faq];
            }
        }
        $service->save();
    }

    /** A confirmed guest order with the coupon; opens by reference + phone like any guest order. */
    private function order(Product $tyre, Product $gauge): Order
    {
        if ($order = Order::where('reference', self::ORDER)->first()) {
            return $order;
        }
        $gov = Governorate::where('code', 'BGD')->first() ?? Governorate::first();
        $lines = [[$tyre, 2], [$gauge, 1]];
        $subtotal = array_sum(array_map(fn ($l) => $l[1] * (float) $l[0]->price, $lines));
        $discount = round($subtotal * 0.10);
        $shipping = (float) ($gov?->shipping_fee ?? 0);
        $order = Order::create([
            'reference' => self::ORDER, 'type' => 'delivery', 'status' => 'confirmed', 'payment_method' => 'cod', 'payment_status' => 'pending',
            'governorate_id' => $gov?->id, 'subtotal' => $subtotal, 'discount' => $discount, 'offer_id' => Offer::where('code', self::COUPON)->value('id'),
            'shipping_fee' => $shipping, 'installation_fee' => 0, 'total' => $subtotal - $discount + $shipping,
            'customer_name' => 'زبون تجريبي', 'customer_phone' => self::PHONE, 'customer_locale' => 'ar', 'is_guest' => true,
            'phone_normalized' => Phone::normalize(self::PHONE), 'shipping_address' => 'بغداد - الكرادة (طلب تجريبي)', 'placed_at' => now(),
        ]);
        foreach ($lines as [$product, $qty]) {
            $order->items()->create([
                'product_id' => $product->id, 'product_name' => $product->translate('ar')?->name ?? $product->sku, 'product_sku' => $product->sku,
                'quantity' => $qty, 'unit_price' => $product->price, 'total' => $qty * (float) $product->price,
            ]);
        }

        return $order;
    }
}
