<?php

namespace App\Livewire\Admin\Auth;

use Illuminate\Support\Facades\Auth;
use Livewire\Attributes\Layout;
use Livewire\Component;

class Login extends Component
{
    public string $email = '';
    public string $password = '';
    public bool $remember = false;

    public function submit(): mixed
    {
        $data = $this->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        // H-05: brute-force guard — 5 tries per minute per email+IP
        $key = 'admin-login:' . mb_strtolower($data['email']) . '|' . request()->ip();
        if (\Illuminate\Support\Facades\RateLimiter::tooManyAttempts($key, 5)) {
            $this->addError('email', __('messages.admin.login_throttled', ['seconds' => \Illuminate\Support\Facades\RateLimiter::availableIn($key)]));
            return null;
        }
        \Illuminate\Support\Facades\RateLimiter::hit($key, 60);

        $existing = \App\Models\Admin::where('email', $data['email'])->first();
        if ($existing && !$existing->is_active && \Illuminate\Support\Facades\Hash::check($data['password'], $existing->password)) {
            $this->addError('email', __('messages.admin.account_inactive'));
            return null;
        }

        if (
            !Auth::guard('admin')->attempt(
                ['email' => $data['email'], 'password' => $data['password'], 'is_active' => true],
                $this->remember
            )
        ) {
            $this->addError('email', __('messages.admin.invalid_login'));
            return null;
        }

        \Illuminate\Support\Facades\RateLimiter::clear($key);
        Auth::guard('admin')->user()->update(['last_login_at' => now()]);

        session()->regenerate();

        return redirect()->intended(route('admin.dashboard'));
    }

    #[Layout('components.admin.base')]
    public function render()
    {
        return view('livewire.admin.auth.login');
    }
}
