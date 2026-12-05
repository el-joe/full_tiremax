<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::table('orders', function (Blueprint $t) {
            $t->decimal('down_payment', 12, 2)->nullable();
            $t->unsignedTinyInteger('installment_months')->nullable();
            $t->string('payment_proof')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('orders', fn (Blueprint $t) => $t->dropColumn(['down_payment', 'installment_months', 'payment_proof']));
    }
};
