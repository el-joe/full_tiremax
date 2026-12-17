<?php

use App\Models\Setting;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;
use Spatie\Permission\PermissionRegistrar;

return new class extends Migration {
    private const PERMISSIONS = ['products.view_cost', 'products.update_stock', 'reports.view', 'reports.financial'];
    private const WEBHOOK = ['webhook_enabled' => ['bool', '0'], 'webhook_url' => ['string', null], 'webhook_secret' => ['string', null]];

    public function up(): void
    {
        // invoices created directly in Daftra can contain products the store does not have
        Schema::table('order_items', fn (Blueprint $t) => $t->foreignId('product_id')->nullable()->change());
        Schema::table('offers', function (Blueprint $t) {
            $t->boolean('notify_customers')->default(false); // tell the customers inside the site once the offer starts
            $t->timestamp('announced_at')->nullable();
        });

        foreach (self::WEBHOOK as $key => [$cast, $value]) {
            $s = Setting::firstOrNew(['group' => 'webhook', 'key' => $key]);
            if (!$s->exists) {
                $s->fill(['cast' => $cast, 'is_translatable' => false])->save();
                foreach (['ar', 'en'] as $loc) {
                    $s->translateOrNew($loc)->value = $value;
                }
                $s->save();
            }
        }

        if (!Role::where('guard_name', 'admin')->exists()) {
            return; // fresh database: RolePermissionSeeder creates everything
        }
        app(PermissionRegistrar::class)->forgetCachedPermissions();
        foreach (self::PERMISSIONS as $p) {
            Permission::findOrCreate($p, 'admin');
        }
        // nobody loses what they could already do; only the revenue figures become restricted
        foreach (Role::where('guard_name', 'admin')->with('permissions')->get() as $role) {
            $has = $role->permissions->pluck('name');
            $role->givePermissionTo(array_merge(
                $has->contains('products.update') ? ['products.view_cost', 'products.update_stock'] : [],
                $has->contains('dashboard.view') ? ['reports.view'] : [],
                $role->name === 'super-admin' ? self::PERMISSIONS : [],
            ));
        }
        foreach (\Database\Seeders\RolePermissionSeeder::staffRoles() as $name => $permissions) {
            if (!Role::where('name', $name)->where('guard_name', 'admin')->exists()) {
                Role::create(['name' => $name, 'guard_name' => 'admin'])
                    ->givePermissionTo(Permission::where('guard_name', 'admin')->whereIn('name', $permissions)->get());
            }
        }
        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        Permission::whereIn('name', self::PERMISSIONS)->delete();
        Setting::where('group', 'webhook')->delete();
        Schema::table('offers', fn (Blueprint $t) => $t->dropColumn(['notify_customers', 'announced_at']));
        DB::table('order_items')->whereNull('product_id')->delete();
        Schema::table('order_items', fn (Blueprint $t) => $t->foreignId('product_id')->nullable(false)->change());
    }
};
