<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Spec p.3: a tyre showed load/speed "94220". Old rows keep the speed in km/h ("220") or the load index with
 * the speed letter ("91H"); the storefront prints both fields side by side. New writes are cleaned in TireSpec.
 */
return new class extends Migration {
    public function up(): void
    {
        foreach (DB::table('tire_specs')->get(['id', 'load_index', 'speed_rating']) as $row) {
            $clean = ['load_index' => \App\Models\TireSpec::cleanLoadIndex($row->load_index), 'speed_rating' => \App\Models\TireSpec::cleanSpeedRating($row->speed_rating)];
            // "91H" with an empty speed field: keep the letter
            if ($clean['speed_rating'] === null && $row->speed_rating === null && preg_match('/^\d{2,3}\s*([A-Za-z]{1,2})$/', (string) $row->load_index, $m)) {
                $clean['speed_rating'] = strtoupper($m[1]);
            }
            if ($clean['load_index'] !== $row->load_index || $clean['speed_rating'] !== $row->speed_rating) {
                DB::table('tire_specs')->where('id', $row->id)->update($clean);
            }
        }
    }

    public function down(): void {}
};
