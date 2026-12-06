<?php

use App\Models\Setting;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

return new class extends Migration
{
    private function seed(string $group, string $key, string $cast, bool $tr, ?string $value = null, ?array $ar_en = null): void
    {
        $s = Setting::firstOrCreate(['key' => $key], ['group' => $group, 'cast' => $cast, 'is_translatable' => $tr, 'value' => $tr ? null : $value]);
        if ($ar_en && !$s->translate('en')?->value) {
            foreach (['ar', 'en'] as $i => $l) {
                $s->translateOrNew($l)->value = $ar_en[$i];
            }
            $s->save();
        } elseif (!$tr && $value !== null && !$s->translate('en')?->value) {
            foreach (['ar', 'en'] as $l) {
                $s->translateOrNew($l)->value = $value;
            }
            $s->save();
        }
    }

    public function up(): void
    {
        Schema::create('articles', function (Blueprint $t) {
            $t->id();
            $t->string('slug')->unique();
            $t->string('cover')->nullable();
            $t->string('video_url')->nullable();
            $t->string('category', 30)->default('tires'); // tires | batteries | guide
            $t->boolean('is_published')->default(true);
            $t->timestamp('published_at')->nullable();
            $t->timestamps();
            $t->softDeletes();
            $t->index(['is_published', 'published_at']);
        });
        Schema::create('article_translations', function (Blueprint $t) {
            $t->id();
            $t->foreignId('article_id')->constrained()->cascadeOnDelete();
            $t->string('locale', 5)->index();
            $t->string('title');
            $t->string('excerpt', 500)->nullable();
            $t->longText('body')->nullable();
            $t->unique(['article_id', 'locale']);
        });
        Schema::create('vehicle_tire_sizes', function (Blueprint $t) {
            $t->id();
            $t->foreignId('vehicle_id')->constrained()->cascadeOnDelete();
            $t->unsignedSmallInteger('width');
            $t->unsignedTinyInteger('aspect_ratio');
            $t->unsignedTinyInteger('rim_diameter');
            $t->unique(['vehicle_id', 'width', 'aspect_ratio', 'rim_diameter'], 'vts_unique');
        });

        // Home-page content & tracking (all editable in admin → Settings)
        $this->seed('home', 'announcement_enabled', 'bool', false, '0');
        $this->seed('home', 'announcement_text', 'string', true, null, ['خصومات وعروض خاصة لفترة محدودة', 'Special discounts and offers for a limited time']);
        $this->seed('home', 'announcement_link', 'string', false, '/store');
        $this->seed('home', 'hero_media_type', 'string', false, 'image'); // image | video
        $this->seed('home', 'hero_image', 'image', false);
        $this->seed('home', 'hero_video_url', 'string', false); // mp4 url, or YouTube/Facebook link
        $this->seed('home', 'hero_poster', 'image', false);
        $this->seed('home', 'about_title', 'string', true, null, ['من نحن', 'About Us']);
        $this->seed('home', 'about_text', 'text', true, null, [
            'تاير ماكس شركة متخصصة في بيع وتركيب الإطارات والبطاريات بأحدث الأجهزة الأمريكية، منذ تأسيسها ونحن نخدم زبائننا بجودة عالية وأسعار منافسة وخدمات ما بعد البيع. رؤيتنا أن نكون الوجهة الأولى للعناية بالمركبة في العراق.',
            'Tire Max specialises in selling and fitting tires and batteries with the latest American equipment. Since our founding we serve customers with high quality, competitive prices and after-sales care. Our vision is to be the first destination for vehicle care in Iraq.',
        ]);
        $this->seed('home', 'about_image', 'image', false);
        $this->seed('home', 'expert_phone', 'string', false); // falls back to whatsapp_number / site_phone
        $this->seed('home', 'google_reviews_url', 'string', false);
        $this->seed('tracking', 'meta_pixel_id', 'string', false);
        $this->seed('tracking', 'meta_capi_token', 'string', false);
        $this->seed('tracking', 'ga4_measurement_id', 'string', false);
        $this->seed('tracking', 'gsc_verification', 'string', false);

        // permissions for the new admin modules
        foreach (['articles' => ['view', 'create', 'update', 'delete']] as $mod => $actions) {
            foreach ($actions as $a) {
                Permission::findOrCreate("$mod.$a", 'admin');
            }
        }
        foreach (['super-admin', 'content-manager'] as $r) {
            if ($role = Role::where('name', $r)->where('guard_name', 'admin')->first()) {
                $role->givePermissionTo(array_map(fn ($a) => "articles.$a", ['view', 'create', 'update', 'delete']));
            }
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('vehicle_tire_sizes');
        Schema::dropIfExists('article_translations');
        Schema::dropIfExists('articles');
        Setting::whereIn('key', ['announcement_enabled', 'announcement_text', 'announcement_link', 'hero_media_type', 'hero_image', 'hero_video_url', 'hero_poster', 'about_title', 'about_text', 'about_image', 'expert_phone', 'google_reviews_url', 'meta_pixel_id', 'meta_capi_token', 'ga4_measurement_id', 'gsc_verification'])->delete();
        Permission::where('name', 'like', 'articles.%')->delete();
    }
};
