<?php

use App\Models\Setting;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Storage;

return new class extends Migration
{
    // Default promo banners (designed in Penpot); admins replace or remove them in Settings → home.
    private const DEFAULTS = [
        'card_banner_1' => 'card-banner-free-install-ar.png',
        'card_banner_2' => 'card-banner-half-price-ar.png',
    ];

    public function up(): void
    {
        foreach (self::DEFAULTS as $key => $file) {
            $setting = Setting::where('key', $key)->first();
            if (! $setting || $setting->value) {
                continue;
            }
            $path = "settings/$file";
            Storage::disk('public')->put($path, file_get_contents(database_path("seeders/assets/$file")));
            $setting->update(['value' => $path]);
        }
    }

    public function down(): void
    {
        // keep whatever the admin has set
    }
};
