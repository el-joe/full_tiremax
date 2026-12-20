<?php

use App\Models\Setting;
use App\Models\WhatsappTemplate;
use Database\Seeders\WhatsappTemplateSeeder;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Store redesign 2026-12: media, first-order / next-order offers, add-on, pickup booking, alerts, cart reminder consent. */
return new class extends Migration {
    private const SETTINGS = ['welcome_offer_code' => ['string', null], 'addon_product_id' => ['int', null], 'installation_fee_per_tire' => ['int', '5000']];

    public function up(): void
    {
        Schema::table('products', function (Blueprint $t) {
            $t->string('video')->nullable();
            $t->string('video_poster')->nullable();
        });
        Schema::table('reviews', function (Blueprint $t) {
            $t->string('kind', 10)->default('text')->index(); // text | chat | photo | video
            $t->string('media')->nullable();
            $t->string('poster')->nullable();
        });
        Schema::table('services', function (Blueprint $t) {
            $t->string('video')->nullable();
            $t->string('video_poster')->nullable();
        });
        Schema::table('service_translations', function (Blueprint $t) {
            $t->text('long_description')->nullable();
            $t->json('faqs')->nullable(); // [{question, answer}]
        });
        Schema::table('offers', function (Blueprint $t) {
            $t->boolean('first_order_only')->default(false);
            $t->string('phone', 20)->nullable(); // next-order coupon of a guest: bound to the phone of the order
        });
        Schema::table('orders', fn (Blueprint $t) => $t->foreignId('next_offer_id')->nullable());
        Schema::table('carts', function (Blueprint $t) {
            $t->boolean('reminder_consent')->default(false);
            $t->string('reminder_phone', 20)->nullable();
            $t->string('reminder_locale', 5)->nullable();
        });
        Schema::create('product_alerts', function (Blueprint $t) {
            $t->id();
            $t->foreignId('product_id')->constrained()->cascadeOnDelete();
            $t->string('type', 10); // stock | price
            $t->foreignId('customer_id')->nullable()->constrained()->cascadeOnDelete();
            $t->string('guest_token', 64)->nullable()->index();
            $t->string('phone', 20);
            $t->string('name', 120)->nullable();
            $t->string('locale', 5)->default('ar');
            $t->decimal('price_at_subscription', 12, 2);
            $t->timestamp('closed_at')->nullable(); // sent once or cancelled by the customer
            $t->timestamps();
            $t->index(['closed_at', 'type']);
        });

        foreach (self::SETTINGS as $key => [$cast, $value]) {
            $setting = Setting::firstOrCreate(['key' => $key], ['group' => 'checkout', 'cast' => $cast, 'is_translatable' => false]);
            if ($setting->wasRecentlyCreated && $value !== null) {
                // `value` is a translated column: write every locale, as the settings screen does
                foreach (['ar', 'en'] as $locale) {
                    $setting->translateOrNew($locale)->value = $value;
                }
                $setting->save();
            }
        }

        if (WhatsappTemplate::exists()) {
            (new WhatsappTemplateSeeder())->run(); // adds the two alert templates, never overwrites
        }
    }

    public function down(): void
    {
        Setting::whereIn('key', array_keys(self::SETTINGS))->delete();
        Schema::dropIfExists('product_alerts');
        Schema::table('carts', fn (Blueprint $t) => $t->dropColumn(['reminder_consent', 'reminder_phone', 'reminder_locale']));
        Schema::table('orders', fn (Blueprint $t) => $t->dropColumn('next_offer_id'));
        Schema::table('offers', fn (Blueprint $t) => $t->dropColumn(['first_order_only', 'phone']));
        Schema::table('service_translations', fn (Blueprint $t) => $t->dropColumn(['long_description', 'faqs']));
        Schema::table('services', fn (Blueprint $t) => $t->dropColumn(['video', 'video_poster']));
        Schema::table('reviews', fn (Blueprint $t) => $t->dropColumn(['kind', 'media', 'poster']));
        Schema::table('products', fn (Blueprint $t) => $t->dropColumn(['video', 'video_poster']));
    }
};
