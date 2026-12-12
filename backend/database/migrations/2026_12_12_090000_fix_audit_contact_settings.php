<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Audit C-02/H-08: the default email points at an unregistered domain and the TikTok
 * button was set to a Facebook URL. Only values still equal to the broken ones are touched.
 */
return new class extends Migration
{
    public function up(): void
    {
        $fix = function (string $key, callable $isBroken, ?string $new) {
            $id = DB::table('settings')->where('key', $key)->value('id');
            if (!$id) {
                return;
            }
            foreach (DB::table('setting_translations')->where('setting_id', $id)->get() as $row) {
                if ($isBroken((string) $row->value)) {
                    DB::table('setting_translations')->where('id', $row->id)->update(['value' => $new]);
                }
            }
            if (\Illuminate\Support\Facades\Schema::hasColumn('settings', 'value') && $isBroken((string) DB::table('settings')->where('id', $id)->value('value'))) {
                DB::table('settings')->where('id', $id)->update(['value' => $new]);
            }
        };
        $fix('site_email', fn ($v) => str_ends_with(strtolower($v), '@iraqmaxtire.iq'), 'info@tiremaxiq.com');
        // a TikTok slot holding a non-TikTok link is cleared (icon hidden) until the real handle is entered
        $fix('tiktok', fn ($v) => $v !== '' && !str_contains(strtolower($v), 'tiktok.com'), null);
        \App\Services\PublicSettings::flush();
    }

    public function down(): void
    {
    }
};
