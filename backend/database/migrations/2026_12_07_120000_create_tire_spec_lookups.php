<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

/**
 * Admin-managed option lists for tire specifications (width, aspect ratio, rim, load index, speed rating)
 * and a list of full tire sizes that vehicles pick from. Products keep storing the values in tire_specs,
 * so the API / Flutter app / fitment matching are unchanged.
 */
return new class extends Migration
{
    private const SPEED = ['L' => 120, 'M' => 130, 'N' => 140, 'P' => 150, 'Q' => 160, 'R' => 170, 'S' => 180, 'T' => 190, 'U' => 200, 'H' => 210, 'V' => 240, 'W' => 270, 'Y' => 300, 'Z' => 240];

    public function up(): void
    {
        Schema::create('tire_spec_options', function (Blueprint $t) {
            $t->id();
            $t->string('type', 20); // width | aspect_ratio | rim_diameter | load_index | speed_rating
            $t->string('value', 10);
            $t->string('label', 60)->nullable();
            $t->boolean('is_active')->default(true);
            $t->unsignedSmallInteger('sort_order')->default(0);
            $t->timestamps();
            $t->unique(['type', 'value']);
            $t->index(['type', 'is_active', 'sort_order']);
        });

        Schema::create('tire_sizes', function (Blueprint $t) {
            $t->id();
            $t->unsignedSmallInteger('width');
            $t->unsignedTinyInteger('aspect_ratio');
            $t->unsignedTinyInteger('rim_diameter');
            $t->boolean('is_active')->default(true);
            $t->timestamps();
            $t->unique(['width', 'aspect_ratio', 'rim_diameter']);
        });

        $now = now();
        $rows = [];
        $add = function (string $type, $values, ?callable $label = null) use (&$rows, $now) {
            $values = collect($values)->map(fn ($v) => (string) $v)->filter(fn ($v) => $v !== '')->unique()->values();
            $sorted = is_numeric($values->first()) ? $values->sortBy(fn ($v) => (float) $v)->values() : $values;
            foreach ($sorted as $i => $v) {
                $rows[] = ['type' => $type, 'value' => $v, 'label' => $label ? $label($v) : null, 'is_active' => true, 'sort_order' => $i, 'created_at' => $now, 'updated_at' => $now];
            }
        };
        $specs = DB::table('tire_specs')->get(['width', 'aspect_ratio', 'rim_diameter', 'load_index', 'speed_rating']);
        $vts = DB::table('vehicle_tire_sizes')->get(['width', 'aspect_ratio', 'rim_diameter']);

        $add('width', array_merge(range(125, 355, 10), $specs->pluck('width')->all(), $vts->pluck('width')->all()));
        $add('aspect_ratio', array_merge(range(25, 85, 5), $specs->pluck('aspect_ratio')->all(), $vts->pluck('aspect_ratio')->all()));
        $add('rim_diameter', array_merge(range(12, 24), $specs->pluck('rim_diameter')->all(), $vts->pluck('rim_diameter')->all()));
        // legacy values like "91H" carry the speed letter: keep only the number
        $add('load_index', array_merge(range(60, 125), $specs->pluck('load_index')->map(fn ($v) => preg_replace('/\D/', '', (string) $v))->all()));
        $speeds = array_unique(array_merge(array_keys(self::SPEED), $specs->pluck('speed_rating')->filter()->map(fn ($v) => strtoupper($v))->all()));
        foreach (array_values($speeds) as $i => $v) {
            $rows[] = ['type' => 'speed_rating', 'value' => $v, 'label' => isset(self::SPEED[$v]) ? ($v === 'Z' ? 'Z — 240+ km/h' : "$v — " . self::SPEED[$v] . ' km/h') : null, 'is_active' => true, 'sort_order' => $i, 'created_at' => $now, 'updated_at' => $now];
        }
        foreach (array_chunk($rows, 200) as $chunk) {
            DB::table('tire_spec_options')->insertOrIgnore($chunk);
        }

        $sizes = $specs->concat($vts)->map(fn ($s) => ['width' => $s->width, 'aspect_ratio' => $s->aspect_ratio, 'rim_diameter' => $s->rim_diameter])
            ->unique(fn ($s) => implode('/', $s))->map(fn ($s) => $s + ['is_active' => true, 'created_at' => $now, 'updated_at' => $now]);
        DB::table('tire_sizes')->insertOrIgnore($sizes->values()->all());

        foreach (['view', 'create', 'update', 'delete'] as $a) {
            Permission::findOrCreate("tire_specs.$a", 'admin');
        }
        foreach (['super-admin', 'content-manager'] as $r) {
            Role::where('name', $r)->where('guard_name', 'admin')->first()?->givePermissionTo(array_map(fn ($a) => "tire_specs.$a", ['view', 'create', 'update', 'delete']));
        }
        app(\Spatie\Permission\PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        Schema::dropIfExists('tire_sizes');
        Schema::dropIfExists('tire_spec_options');
        Permission::where('name', 'like', 'tire_specs.%')->delete();
    }
};
