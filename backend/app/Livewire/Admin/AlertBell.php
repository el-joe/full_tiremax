<?php

namespace App\Livewire\Admin;

use Livewire\Component;

/** Topbar bell: new orders, new bookings and system problems for the signed-in admin. */
class AlertBell extends Component
{
    public function open(string $id)
    {
        $alert = auth('admin')->user()->notifications()->findOrFail($id);
        $alert->markAsRead();

        return $alert->data['url'] ?? null ? $this->redirect($alert->data['url']) : null;
    }

    public function readAll(): void
    {
        auth('admin')->user()->unreadNotifications()->update(['read_at' => now()]);
    }

    public function render()
    {
        $admin = auth('admin')->user();

        return view('livewire.admin.alert-bell', [
            'alerts' => $admin->notifications()->limit(12)->get(),
            'unread' => $admin->unreadNotifications()->count(),
        ]);
    }
}
