<main class="grid min-h-dvh bg-surface lg:grid-cols-2">
    <div class="flex items-center justify-center px-5 py-10">
        <form wire:submit="submit" class="w-full max-w-sm space-y-5">
            <img src="{{ asset('images/admin/logo.webp') }}" alt="Tire Max Iraq" width="178" height="70" class="rounded-lg bg-white">
            <div>
                <h1 class="text-2xl font-bold">{{ __('messages.admin.login_title') }}</h1>
                <p class="mt-1 text-sm text-muted">{{ __('messages.admin.ui.login_hint') }}</p>
            </div>
            <div>
                <label class="adm-label" for="email">{{ __('messages.admin.email') }}</label>
                <input id="email" type="email" dir="ltr" wire:model="email" autocomplete="username" autofocus required class="adm-input !min-h-11 w-full" @error('email') aria-invalid="true" aria-describedby="email-error" @enderror>
                @error('email') <p id="email-error" class="adm-error" role="alert">{{ $message }}</p> @enderror
            </div>
            <div x-data="{ show: false }">
                <label class="adm-label" for="password">{{ __('messages.admin.password') }}</label>
                <div class="relative" dir="ltr">
                    <input id="password" :type="show ? 'text' : 'password'" type="password" wire:model="password" autocomplete="current-password" required class="adm-input !min-h-11 w-full !pe-11">
                    <button type="button" class="adm-icon-btn absolute end-0.5 top-0.5" @click="show = !show" :aria-pressed="show.toString()" aria-label="{{ __('messages.admin.ui.show_password') }}"><x-admin.icon name="eye" /></button>
                </div>
                @error('password') <p class="adm-error" role="alert">{{ $message }}</p> @enderror
            </div>
            <label class="flex w-fit cursor-pointer items-center gap-2 text-sm"><input type="checkbox" wire:model="remember" class="adm-check"> {{ __('messages.admin.remember') }}</label>
            <button type="submit" class="adm-btn adm-btn-primary !min-h-11 w-full" wire:loading.attr="disabled" wire:target="submit">
                <span wire:loading.remove wire:target="submit">{{ __('messages.admin.sign_in') }}</span>
                <span wire:loading wire:target="submit">{{ __('messages.admin.loading') }}</span>
            </button>
        </form>
    </div>
    <div class="relative hidden bg-nav lg:block">
        <img src="{{ asset('images/admin/login.webp') }}" alt="" class="absolute inset-0 h-full w-full object-cover">
        <p class="absolute start-8 bottom-8 max-w-xs text-lg font-semibold text-white">{{ __('messages.admin.ui.tagline') }}</p>
    </div>
</main>
