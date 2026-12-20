<?php

namespace App\Services;

use App\Models\Product;
use App\Models\Setting;
use App\Support\Phone;
use Illuminate\Support\Facades\Cache;

class PublicSettings
{
    private const LOCALES = ['ar', 'en'];
    private const PLAIN = ['site_email', 'site_phone', 'whatsapp_number'];
    private const TRANSLATED = ['site_name', 'site_tagline', 'address', 'whatsapp_default_message'];
    private const HOME_PLAIN = ['announcement_link', 'hero_media_type', 'hero_video_url', 'expert_phone', 'google_reviews_url', 'installments_count'];
    private const HOME_TR = ['announcement_text', 'about_title', 'about_text'];
    private const HOME_IMG = ['hero_image', 'hero_poster', 'hero_video', 'about_image', 'card_banner_1', 'card_banner_2', 'service_image_maintenance', 'service_image_booking', 'service_image_battery', 'service_image_tire', 'why_us_image_1', 'why_us_image_2', 'why_us_image_3'];
    private const TRACKING = ['meta_pixel_id', 'ga4_measurement_id', 'gsc_verification']; // never meta_capi_token
    private const SOCIAL = ['instagram', 'facebook', 'tiktok', 'snapchat', 'youtube'];

    public static function get(string $locale): array
    {
        $locale = in_array($locale, self::LOCALES, true) ? $locale : 'en';

        return Cache::remember("public_settings.$locale", 60, fn () => self::build($locale));
    }

    public static function flush(): void
    {
        foreach (self::LOCALES as $l) {
            Cache::forget("public_settings.$l");
        }
    }

    private static function build(string $locale): array
    {
        $rows = Setting::with('translations')
            ->whereIn('key', array_merge(self::PLAIN, self::TRANSLATED, self::SOCIAL, self::HOME_PLAIN, self::HOME_TR, self::HOME_IMG, self::TRACKING, ['whatsapp_button_enabled', 'announcement_enabled']))
            ->whereIn('group', ['general', 'social', 'home', 'tracking'])
            ->get()->keyBy('key');

        $val = fn (string $k) => $rows->get($k)?->getTypedValue($locale);

        $out = [];
        foreach (array_merge(self::TRANSLATED, self::PLAIN) as $k) {
            $out[$k] = $val($k);
        }
        $out['social'] = [];
        foreach (self::SOCIAL as $k) {
            $out['social'][$k] = $val($k) ?: null;
        }

        $digits = Phone::normalize($out['whatsapp_number']);
        $msg = (string) ($out['whatsapp_default_message'] ?? '');
        $out['whatsapp_url'] = $digits ? 'https://wa.me/' . $digits . ($msg !== '' ? '?text=' . rawurlencode($msg) : '') : null;
        $out['whatsapp_url_fallback'] = $digits ? 'https://api.whatsapp.com/send?phone=' . $digits . ($msg !== '' ? '&text=' . rawurlencode($msg) : '') : null;
        $out['whatsapp_button_enabled'] = (bool) ($val('whatsapp_button_enabled') ?? true);

        foreach (array_merge(self::HOME_PLAIN, self::HOME_TR, self::TRACKING) as $k) {
            $out[$k] = $val($k) ?: null;
        }
        foreach (self::HOME_IMG as $k) {
            $v = $val($k);
            $out[$k] = $v ? asset('storage/' . $v) : null;
        }
        $out['announcement_enabled'] = (bool) $val('announcement_enabled');
        $expert = Phone::normalize($out['expert_phone'] ?: ($out['whatsapp_number'] ?: $out['site_phone']));
        $out['expert_call_url'] = $expert ? 'tel:+' . $expert : null;
        $out['expert_whatsapp_url'] = $expert ? 'https://wa.me/' . $expert : null;

        $out['installation_fee_per_tire'] = (int) Setting::getValue('checkout', 'installation_fee_per_tire', 5000);
        // offered only while it can really be bought (cached for a minute like the rest)
        $addon = Product::active()->where('stock', '>', 0)->with(['images', 'activeFlashSale'])->find((int) Setting::getValue('checkout', 'addon_product_id'));
        $out['addon_product'] = $addon ? [
            'id' => $addon->id,
            'name' => $addon->translate($locale)?->name ?? $addon->name,
            'price' => $addon->effective_price,
            'image' => $addon->primaryImageUrl(),
            'stock' => $addon->stock,
        ] : null;

        return $out;
    }
}
