<?php

use App\Models\Setting;
use Illuminate\Database\Migrations\Migration;

return new class extends Migration
{
    // uploaded hero video file (Settings → home); hero_video_url stays for external links
    public function up(): void
    {
        Setting::firstOrCreate(['key' => 'hero_video'], ['group' => 'home', 'cast' => 'video', 'is_translatable' => false]);
    }

    public function down(): void
    {
        Setting::where('key', 'hero_video')->delete();
    }
};
