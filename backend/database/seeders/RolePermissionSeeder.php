<?php

namespace Database\Seeders;

use App\Support\AdminPermissions;
use Illuminate\Database\Seeder;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;
use Spatie\Permission\PermissionRegistrar;

class RolePermissionSeeder extends Seeder
{
    public function run(): void
    {
        app(PermissionRegistrar::class)->forgetCachedPermissions();

        foreach (AdminPermissions::all() as $p) {
            Permission::firstOrCreate(['name' => $p, 'guard_name' => 'admin']);
        }

        $role = fn (string $name) => Role::firstOrCreate(['name' => $name, 'guard_name' => 'admin']);
        $mod = fn (string ...$m) => collect($m)->flatMap(fn ($x) => AdminPermissions::forModule($x))->all();

        $role('super-admin')->syncPermissions(Permission::where('guard_name', 'admin')->get());

        $role('branch-manager')->syncPermissions(array_merge(
            ['dashboard.view', 'reports.view', 'orders.view', 'orders.update', 'orders.change_status', 'bookings.view', 'bookings.update', 'bookings.change_status', 'customers.view'],
        ));

        $role('content-manager')->syncPermissions(array_merge(
            ['dashboard.view', 'reports.view'],
            $mod('products', 'brands', 'categories', 'fitments', 'vehicles', 'offers', 'flash_sales', 'articles'),
            ['reviews.view', 'reviews.moderate'],
        ));

        $role('support')->syncPermissions([
            'dashboard.view',
            'orders.view', 'orders.update', 'orders.change_status',
            'bookings.view', 'bookings.update', 'bookings.change_status',
            'customers.view', 'customers.update',
            'reviews.view', 'reviews.moderate',
            'contact_messages.view', 'contact_messages.manage', 'contact_messages.delete',
        ]);

        foreach (self::staffRoles() as $name => $permissions) {
            $role($name)->syncPermissions($permissions);
        }

        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    /** Staff roles agreed with the client; the general manager is super-admin and customer service is support. */
    public static function staffRoles(): array
    {
        return [
            'sales' => ['dashboard.view', 'reports.view', 'products.view', 'offers.view', 'flash_sales.view', 'customers.view', 'customers.update',
                'orders.view', 'orders.create', 'orders.update', 'orders.change_status', 'orders.export', 'bookings.view', 'bookings.create', 'bookings.update'],
            'warehouse' => ['dashboard.view', 'products.view', 'products.update', 'products.update_stock', 'products.import',
                'orders.view', 'orders.update', 'orders.change_status', 'brands.view', 'categories.view'],
            'maintenance' => ['dashboard.view', 'bookings.view', 'bookings.update', 'bookings.change_status', 'services.view', 'fitments.view', 'vehicles.view'],
        ];
    }
}
