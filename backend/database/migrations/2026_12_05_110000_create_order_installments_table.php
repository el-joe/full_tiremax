<?php

use App\Models\Setting;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('order_installments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->unsignedTinyInteger('sequence'); // 0 = down payment, 1..n = monthly installments
            $t->decimal('amount', 12, 2);
            $t->date('due_date');
            $t->string('status', 20)->default('pending'); // pending | paid
            $t->timestamp('paid_at')->nullable();
            $t->string('paid_note')->nullable();
            $t->timestamps();
            $t->unique(['order_id', 'sequence']);
            $t->index(['status', 'due_date']);
        });

        $defaults = [
            'installments_enabled' => ['bool', '1'],
            'installments_min_down_percent' => ['int', '30'],
            'installments_months' => ['string', '3,6,9,12'],
            'installments_grace_days' => ['int', '0'],
        ];
        foreach ($defaults as $key => [$cast, $value]) {
            Setting::firstOrCreate(['key' => $key], ['group' => 'installments', 'cast' => $cast, 'is_translatable' => false, 'value' => $value]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('order_installments');
    }
};
