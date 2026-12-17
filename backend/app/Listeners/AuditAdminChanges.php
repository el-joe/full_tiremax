<?php

namespace App\Listeners;

use App\Models;
use App\Models\AuditLog;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/**
 * Writes the audit trail for everything an admin edits in the panel, from one place, so a new screen is covered
 * without remembering to log. Orders, bookings, customers, admins and roles log richer entries in their own screens.
 * Registered as a wildcard model listener in AppServiceProvider.
 */
class AuditAdminChanges
{
    /** The Excel import writes one summary entry instead of thousands. */
    public static bool $paused = false;

    private const MODELS = [
        Models\Product::class, Models\TireSpec::class, Models\BatterySpec::class, Models\Brand::class, Models\Category::class,
        Models\Fitment::class, Models\Vehicle::class, Models\VehicleMake::class, Models\VehicleModel::class, Models\VehicleTireSize::class,
        Models\TireSize::class, Models\TireSpecOption::class, Models\Branch::class, Models\BranchSchedule::class, Models\Governorate::class,
        Models\City::class, Models\Service::class, Models\Offer::class, Models\FlashSale::class, Models\Article::class, Models\Review::class,
        Models\ContactMessage::class, Models\PaymentGateway::class, Models\Setting::class, Models\WhatsappTemplate::class,
    ];

    private const SECRET = '/password|secret|token|api_key|credential|hmac/i';

    public function handle(string $event, array $payload): void
    {
        $model = $payload[0] ?? null;
        if (self::$paused || !$model instanceof Model || !auth('admin')->check()) {
            return;
        }
        $verb = Str::between($event, 'eloquent.', ':'); // created | updated | deleted
        $class = $model::class;
        $translation = str_ends_with($class, 'Translation');
        $owner = $translation ? substr($class, 0, -strlen('Translation')) : $class;
        // texts are stored in <Model>Translation rows; their creation belongs to the parent's own "created" entry
        if (!in_array($owner, self::MODELS, true) || ($translation && $verb !== 'updated')) {
            return;
        }

        $name = Str::snake(class_basename($owner));
        $subjectId = $translation ? $model->getAttribute("{$name}_id") : $model->getKey();
        $new = $verb === 'updated' ? $model->getChanges() : ($verb === 'created' ? $model->getAttributes() : []);
        unset($new['updated_at'], $new['created_at'], $new['id']);
        if ($verb === 'updated' && !$new) {
            return;
        }
        $old = $verb === 'updated' ? array_intersect_key($model->getPrevious(), $new) : ($verb === 'deleted' ? $model->getOriginal() : []);
        $secretSetting = $owner === Models\Setting::class
            && preg_match(self::SECRET, (string) ($translation ? Models\Setting::whereKey($subjectId)->value('key') : $model->key));

        $clean = fn (array $values) => collect($values)->map(fn ($v, $k) => match (true) {
            preg_match(self::SECRET, $k) || ($secretSetting && $k === 'value') => $v === null ? null : '••••',
            is_string($v) => Str::limit($v, 300),
            default => $v,
        })->all();

        AuditLog::create([
            'admin_id' => auth('admin')->id(),
            'action' => "$name.$verb",
            'subject_type' => $owner,
            'subject_id' => $subjectId,
            'changes' => ['old' => $clean($old), 'new' => $clean($new)] + ($translation ? ['locale' => $model->locale] : []),
            'ip' => request()->ip(),
            'user_agent' => request()->userAgent(),
        ]);
    }
}
