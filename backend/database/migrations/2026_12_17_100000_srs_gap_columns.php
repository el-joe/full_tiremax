<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** Columns for the features agreed with the client that the first delivery left out. */
return new class extends Migration {
    public function up(): void
    {
        Schema::table('orders', function (Blueprint $t) {
            $t->string('shipping_company', 120)->nullable()->after('tracking_number');
            $t->string('source', 20)->default('website')->index(); // website | daftra (invoice created directly in Daftra)
            $t->timestamp('delivered_at')->nullable()->index(); // follow-up messages count from here
        });
        DB::statement("UPDATE orders o SET delivered_at = COALESCE(
            (SELECT MIN(l.created_at) FROM order_status_logs l WHERE l.order_id = o.id AND l.to_status IN ('delivered','completed')),
            o.updated_at) WHERE o.status IN ('delivered','completed')");

        Schema::table('branches', fn (Blueprint $t) => $t->json('closed_dates')->nullable());

        Schema::table('products', function (Blueprint $t) {
            $t->boolean('show_expert_rating')->default(true);
            $t->boolean('show_sales_count')->default(true);
            $t->boolean('show_views_count')->default(true);
            $t->unsignedSmallInteger('installation_minutes')->nullable();
        });
        Schema::table('tire_specs', function (Blueprint $t) {
            $t->unsignedTinyInteger('noise_db')->nullable();
            $t->decimal('weight_kg', 5, 2)->nullable();
        });

        Schema::table('whatsapp_templates', function (Blueprint $t) {
            $t->string('order_type', 20)->nullable();   // basra | delivery | null = all orders
            $t->string('product_type', 20)->nullable(); // tire | battery | null = all products
        });
        // opt-out is by phone because most buyers check out as guests
        Schema::table('automation_settings', fn (Blueprint $t) => $t->string('phone', 20)->nullable()->unique());

        Schema::table('favorites', fn (Blueprint $t) => $t->decimal('last_price', 12, 2)->nullable());
        Schema::table('reviews', fn (Blueprint $t) => $t->string('author_name', 120)->nullable());
    }

    public function down(): void
    {
        Schema::table('orders', fn (Blueprint $t) => $t->dropColumn(['shipping_company', 'source', 'delivered_at']));
        Schema::table('branches', fn (Blueprint $t) => $t->dropColumn('closed_dates'));
        Schema::table('products', fn (Blueprint $t) => $t->dropColumn(['show_expert_rating', 'show_sales_count', 'show_views_count', 'installation_minutes']));
        Schema::table('tire_specs', fn (Blueprint $t) => $t->dropColumn(['noise_db', 'weight_kg']));
        Schema::table('whatsapp_templates', fn (Blueprint $t) => $t->dropColumn(['order_type', 'product_type']));
        Schema::table('automation_settings', fn (Blueprint $t) => $t->dropColumn('phone'));
        Schema::table('favorites', fn (Blueprint $t) => $t->dropColumn('last_price'));
        Schema::table('reviews', fn (Blueprint $t) => $t->dropColumn('author_name'));
    }
};
