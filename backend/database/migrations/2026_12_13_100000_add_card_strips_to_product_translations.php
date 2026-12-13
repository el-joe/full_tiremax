<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Per-product red / yellow text strips on product cards (client request 2026-12-13). Empty = hidden. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('product_translations', function (Blueprint $t) {
            $t->string('promo_red', 80)->nullable()->after('usage_notes');
            $t->string('promo_yellow', 80)->nullable()->after('promo_red');
        });
    }

    public function down(): void
    {
        Schema::table('product_translations', fn (Blueprint $t) => $t->dropColumn(['promo_red', 'promo_yellow']));
    }
};
