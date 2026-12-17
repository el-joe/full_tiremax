<?php

namespace App\Services;

use App\Events\BookingCreated;
use App\Notifications\BookingCreatedNotification;
use App\Notifications\BookingStatusChangedNotification;
use App\Models\Booking;
use App\Models\Branch;
use App\Models\Customer;
use App\Models\Service;
use App\Support\ApiException;
use App\Support\Actor;
use Carbon\Carbon;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class BookingService
{
    public function paginateForCustomer(Customer $customer, array $filters = []): LengthAwarePaginator
    {
        return $customer->bookings()
            ->with(['customer', 'branch', 'branch.translations', 'service', 'service.translations'])
            ->latest('scheduled_at')
            ->paginate((int) ($filters['per_page'] ?? 15));
    }

    public function create(Actor|Customer|null $actor, array $data): Booking
    {
        $actor = $actor instanceof Customer ? new Actor($actor, null) : $actor;
        $customer = $actor?->customer;
        if (!$customer && !$actor?->guestToken) {
            throw ApiException::unauthorized(__('messages.unauthenticated'));
        }

        return DB::transaction(function () use ($actor, $customer, $data) {
            $branch = Branch::findOrFail($data['branch_id']);
            $service = Service::findOrFail($data['service_id']);

            if (!empty($data['order_id'])) {
                $linked = \App\Models\Order::find($data['order_id']);
                if (!$linked || !$actor->owns($linked)) {
                    throw ApiException::forbidden();
                }
            }

            $scheduledAt = Carbon::parse($data['scheduled_at']);

            $this->ensureCapacity($branch, $scheduledAt, $service->duration_minutes);

            $booking = Booking::create([
                'reference' => 'BK-' . now()->format('ymd') . '-' . strtoupper(Str::random(5)),
                'customer_id' => $customer?->id,
                'customer_name' => $data['customer_name'] ?? $customer?->name,
                'customer_phone' => $data['customer_phone'] ?? $customer?->phone,
                'customer_email' => $data['customer_email'] ?? $customer?->email,
                'customer_locale' => $data['locale'] ?? $customer?->locale ?? app()->getLocale(),
                'is_guest' => $customer === null,
                'guest_token' => $customer === null ? $actor->guestToken : null,
                'branch_id' => $branch->id,
                'service_id' => $service->id,
                'order_id' => $data['order_id'] ?? null,
                'scheduled_at' => $scheduledAt,
                'duration_minutes' => $service->duration_minutes,
                'status' => $branch->auto_confirm_bookings
                    ? Booking::STATUS_CONFIRMED
                    : Booking::STATUS_PENDING,
                'customer_notes' => $data['customer_notes'] ?? null,
            ]);

            BookingCreated::dispatch($booking);

            return $booking->load(['branch', 'branch.translations', 'service', 'service.translations']);
        });
    }

    public function changeStatus(Booking $booking, string $status): Booking
    {
        $from = $booking->status;
        $booking->update(['status' => $status]);
        if ($from !== $status) {
            \App\Events\BookingStatusChanged::dispatch($booking, $from);
        }
        return $booking->fresh();
    }

    public function cancel(Booking $booking): Booking
    {
        if (in_array($booking->status, [Booking::STATUS_COMPLETED, Booking::STATUS_CANCELLED], true)) {
            throw ApiException::badRequest(__('messages.cannot_cancel'));
        }
        return $this->changeStatus($booking, Booking::STATUS_CANCELLED);
    }

    public function availableSlots(Branch $branch, Carbon $day, int $durationMinutes = 30): array
    {
        $schedule = $this->openSchedule($branch, $day);
        if (!$schedule) {
            return [];
        }

        $opens = $day->copy()->setTimeFromTimeString($schedule->opens_at);
        $closes = $day->copy()->setTimeFromTimeString($schedule->closes_at);
        $bookings = $this->overlapping($branch, $opens, $closes)->get(['scheduled_at', 'duration_minutes']);
        $now = now()->format('Y-m-d H:i');

        $slots = [];
        // the whole service must fit before closing time
        for ($t = $opens->copy(); $t->copy()->addMinutes($durationMinutes)->lte($closes); $t->addMinutes(30)) {
            $end = $t->copy()->addMinutes($durationMinutes);
            $count = $bookings->filter(fn ($b) => $b->scheduled_at->lt($end)
                && $b->scheduled_at->copy()->addMinutes($b->duration_minutes)->gt($t))->count();
            $slots[] = [
                'time' => $t->format('H:i'),
                'available' => $count < $schedule->capacity && $t->format('Y-m-d H:i') > $now,
                'capacity' => $schedule->capacity,
                'booked' => $count,
            ];
        }
        return $slots;
    }

    protected function ensureCapacity(Branch $branch, Carbon $at, int $durationMinutes): void
    {
        $end = $at->copy()->addMinutes($durationMinutes);
        // the row lock makes two customers racing for the last place wait for each other
        $schedule = $this->openSchedule($branch, $at, lock: true);

        if (!$schedule
            || $at->lt($at->copy()->setTimeFromTimeString($schedule->opens_at))
            || $end->gt($at->copy()->setTimeFromTimeString($schedule->closes_at))) {
            throw ApiException::badRequest(__('messages.branch_closed'));
        }

        if ($this->overlapping($branch, $at, $end)->count() >= $schedule->capacity) {
            throw ApiException::badRequest(__('messages.slot_full'));
        }
    }

    /** Working hours for that day, or null when the branch is closed (weekly day off or a holiday date). */
    private function openSchedule(Branch $branch, Carbon $day, bool $lock = false): ?\App\Models\BranchSchedule
    {
        if (in_array($day->toDateString(), $branch->closed_dates ?? [], true)) {
            return null;
        }
        $schedule = $branch->schedules()->where('day_of_week', (int) $day->dayOfWeek)
            ->when($lock, fn ($q) => $q->lockForUpdate())->first();

        return $schedule && !$schedule->is_closed && $schedule->opens_at && $schedule->closes_at ? $schedule : null;
    }

    private function overlapping(Branch $branch, Carbon $from, Carbon $to): \Illuminate\Database\Eloquent\Builder
    {
        return Booking::where('branch_id', $branch->id)
            ->whereIn('status', [Booking::STATUS_PENDING, Booking::STATUS_CONFIRMED, Booking::STATUS_IN_PROGRESS])
            ->whereRaw('DATE_ADD(scheduled_at, INTERVAL duration_minutes MINUTE) > ? AND scheduled_at < ?', [$from, $to]);
    }
}
