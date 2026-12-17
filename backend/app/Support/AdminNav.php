<?php

namespace App\Support;

use App\Integrations\Daftra;
use App\Models\ContactMessage;
use Illuminate\Support\Collection;

/** The admin menu: one list shared by the sidebar and the topbar breadcrumb. */
class AdminNav
{
    /** section => [icon, [route, permission, label key under messages.admin, icon, route params]] */
    private const SECTIONS = [
        'sales' => ['receipt', [
            ['admin.orders.index', 'orders.view', 'orders', 'cart'],
            ['admin.installments.index', 'orders.view', 'installments_page.nav', 'wallet'],
            ['admin.offers.index', 'offers.view', 'offers', 'tag'],
            ['admin.flash-sales.index', 'flash_sales.view', 'flash_sales', 'zap'],
            ['admin.payment-gateways.index', 'payment_gateways.view', 'payment_gateways', 'card'],
        ]],
        'customers' => ['users', [
            ['admin.bookings.index', 'bookings.view', 'bookings', 'calendar'],
            ['admin.customers.index', 'customers.view', 'customers', 'users'],
            ['admin.reviews.index', 'reviews.view', 'reviews', 'star'],
            ['admin.contact-messages.index', 'contact_messages.view', 'contact_messages', 'mail'],
        ]],
        'catalog' => ['package', [
            ['admin.products.index', 'products.view', 'products', 'package'],
            ['admin.products.import', 'products.import', 'import.nav', 'upload'],
            ['admin.brands.index', 'brands.view', 'brands', 'award'],
            ['admin.categories.index', 'categories.view', 'categories', 'grid'],
            ['admin.fitments.index', 'fitments.view', 'fitments', 'link'],
        ]],
        'vehicles' => ['car', [
            ['admin.vehicles.index', 'vehicles.view', 'vehicles', 'car'],
            ['admin.vehicle-makes.index', 'vehicles.view', 'vehicle_makes', 'factory'],
            ['admin.vehicle-models.index', 'vehicles.view', 'vehicle_models', 'layers'],
        ]],
        'tire_specs' => ['disc', [
            ['admin.tire-specs.index', 'tire_specs.view', 'tire_specs.titles.width', 'width', ['type' => 'width']],
            ['admin.tire-specs.index', 'tire_specs.view', 'tire_specs.titles.aspect_ratio', 'height', ['type' => 'aspect_ratio']],
            ['admin.tire-specs.index', 'tire_specs.view', 'tire_specs.titles.rim_diameter', 'circle', ['type' => 'rim_diameter']],
            ['admin.tire-specs.index', 'tire_specs.view', 'tire_specs.titles.load_index', 'weight', ['type' => 'load_index']],
            ['admin.tire-specs.index', 'tire_specs.view', 'tire_specs.titles.speed_rating', 'gauge', ['type' => 'speed_rating']],
            ['admin.tire-sizes.index', 'tire_specs.view', 'tire_specs.titles.sizes', 'list'],
        ]],
        'locations' => ['store', [
            ['admin.branches.index', 'branches.view', 'branches', 'store'],
            ['admin.services.index', 'services.view', 'services', 'wrench'],
            ['admin.governorates.index', 'governorates.view', 'governorates', 'map'],
        ]],
        'content' => ['chart', [
            ['admin.reports.index', 'reports.view', 'reports', 'chart'],
            ['admin.articles.index', 'articles.view', 'articles', 'article'],
        ]],
        'whatsapp' => ['message', [
            ['admin.whatsapp-templates.index', 'whatsapp.view', 'whatsapp', 'message'],
            ['admin.whatsapp-connection.index', 'whatsapp.view', 'wa_connection', 'signal'],
            ['admin.whatsapp-logs.index', 'whatsapp.view', 'whatsapp_logs', 'history'],
        ]],
        'system' => ['settings', [
            ['admin.settings.index', 'settings.view', 'settings', 'settings'],
            ['admin.admins.index', 'admins.view', 'admins', 'usercog'],
            ['admin.roles.index', 'roles.view', 'roles', 'shield'],
            ['admin.audit-logs.index', 'audit_logs.view', 'audit_logs', 'audit'],
            ['admin.daftra-logs.index', 'daftra_logs.view', 'daftra_logs', 'activity'],
        ]],
    ];

    /** Sections and links the signed-in admin may open, with the current page marked. */
    public static function sections(): Collection
    {
        return once(function () {
            $admin = auth('admin')->user();

            return collect(self::SECTIONS)->map(function ($section, $key) use ($admin) {
                $items = collect($section[1])
                    ->filter(fn ($i) => $admin?->can($i[1]) && ($i[0] !== 'admin.daftra-logs.index' || Daftra::isEnabled()))
                    ->map(fn ($i) => [
                        'url' => route($i[0], $i[4] ?? []),
                        'label' => __('messages.admin.'.$i[2]),
                        'icon' => $i[3],
                        'active' => request()->routeIs($i[0]) && collect($i[4] ?? [])->every(fn ($v, $k) => request()->route($k) === $v),
                        'badge' => $i[0] === 'admin.contact-messages.index' ? ContactMessage::where('status', 'new')->count() : 0,
                    ])->values();

                return ['key' => $key, 'icon' => $section[0], 'label' => __('messages.admin.nav_groups.'.$key), 'items' => $items, 'active' => $items->contains('active', true)];
            })->filter(fn ($s) => $s['items']->isNotEmpty())->values();
        });
    }
}
