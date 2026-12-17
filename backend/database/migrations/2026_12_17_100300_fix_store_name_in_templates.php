<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** The seeded messages signed off with a misspelled, reversed store name. */
return new class extends Migration
{
    public function up(): void
    {
        foreach (['whatsapp_template_translations' => ['subject', 'body'], 'setting_translations' => ['value']] as $table => $columns) {
            foreach ($columns as $column) {
                DB::table($table)->where($column, 'like', '%إيراق ماكس تاير%')
                    ->update([$column => DB::raw("REPLACE(`$column`, 'إيراق ماكس تاير', 'تاير ماكس العراق')")]);
            }
        }
    }

    public function down(): void {}
};
