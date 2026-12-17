<?php

namespace App\Providers;

use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void {}

    public function boot(): void
    {
        // admin uploads (hero video…) may be up to 20 MB, matching PHP's upload_max_filesize
        config(['livewire.temporary_file_upload.rules' => ['required', 'file', 'max:20480']]);

        \Illuminate\Database\Eloquent\Model::preventLazyLoading(!app()->isProduction());
        Gate::before(function ($user, $ability) {
            if ($user instanceof \App\Models\Admin && $user->hasRole('super-admin')) {
                return true;
            }
            return null;
        });

        // Mail transport/from address are admin-managed (settings group "mail"), not .env
        \App\Support\MailSettings::apply();

        // Order/booking listeners are auto-discovered from app/Listeners. Do not also register them here:
        // that ran the Daftra push twice per order.
        foreach (['created', 'updated', 'deleted'] as $verb) {
            Event::listen("eloquent.$verb: *", [\App\Listeners\AuditAdminChanges::class, 'handle']);
        }
        \Illuminate\Support\Facades\Queue::failing(fn ($e) => \App\Support\AdminAlert::send(
            'jobs_failed', 'settings.view', ['job' => class_basename($e->job->resolveName())], everyMinutes: 360));
    }
}
