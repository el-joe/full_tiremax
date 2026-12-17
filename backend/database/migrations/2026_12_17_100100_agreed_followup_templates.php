<?php

use App\Models\WhatsappTemplate;
use Database\Seeders\WhatsappTemplateSeeder;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Follow-up offers agreed with the client: 3 days review, 3 months free balancing, 6 months free nitrogen,
 * 9 months 50% off balancing, 1 year tyre check. Nothing ever sent these templates before, so only the texts
 * that are still the old placeholders are replaced; anything the admin rewrote is kept.
 */
return new class extends Migration {
    private const PLACEHOLDERS = [
        'seasonal_tire_reminder' => 'مرت 3 أشهر على شرائك',
        'balance_check' => 'ننصحك بفحص ضغط إطاراتك',
        'offer_proposal' => 'بصفتك عميلاً مميزاً',
    ];

    public function up(): void
    {
        if (!WhatsappTemplate::exists()) {
            return; // fresh database: the seeder creates them
        }

        foreach (WhatsappTemplateSeeder::followUps() as $data) {
            $template = WhatsappTemplate::with('translations')->firstOrNew(['key' => $data['key']]);
            $old = $template->exists ? (string) $template->translate('ar')?->body : '';
            $isPlaceholder = isset(self::PLACEHOLDERS[$data['key']]) && str_contains($old, self::PLACEHOLDERS[$data['key']]);
            if ($template->exists && !$isPlaceholder) {
                continue;
            }
            WhatsappTemplateSeeder::store($template, $data);
        }
        // "invoice" is sent when the invoice is issued, it is not a delayed follow-up
        DB::table('whatsapp_templates')->where('key', 'invoice')->update(['trigger_after_days' => null]);
        (new WhatsappTemplateSeeder())->run(); // adds any other missing template, never overwrites
    }

    public function down(): void {}
};
