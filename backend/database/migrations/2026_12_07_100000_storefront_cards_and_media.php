<?php

use App\Models\Setting;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // Images the client wants to change from admin → Settings → home (empty = frontend default image).
    private const IMAGES = [
        'card_banner_1', 'card_banner_2',
        'service_image_maintenance', 'service_image_booking', 'service_image_battery', 'service_image_tire',
        'why_us_image_1', 'why_us_image_2', 'why_us_image_3',
    ];

    public function up(): void
    {
        Schema::table('brands', function (Blueprint $t) {
            $t->string('card_banner')->nullable()->after('logo');
        });

        foreach (self::IMAGES as $key) {
            Setting::firstOrCreate(['key' => $key], ['group' => 'home', 'cast' => 'image', 'is_translatable' => false]);
        }
        $s = Setting::firstOrCreate(['key' => 'installments_count'], ['group' => 'home', 'cast' => 'int', 'is_translatable' => false]);
        if (! $s->translate('en')?->value) {
            foreach (['ar', 'en'] as $l) {
                $s->translateOrNew($l)->value = '4';
            }
            $s->save();
        }
    }

    public function down(): void
    {
        Schema::table('brands', fn (Blueprint $t) => $t->dropColumn('card_banner'));
        Setting::whereIn('key', [...self::IMAGES, 'installments_count'])->delete();
    }
};
