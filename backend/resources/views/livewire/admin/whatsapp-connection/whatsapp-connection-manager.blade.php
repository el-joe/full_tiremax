<div class="space-y-4" wire:poll.3s>
    <h2 class="text-2xl font-bold">{{ __('messages.admin.wa_connection') }}</h2>

    @if ($flash)
        <div class="rounded-xl px-4 py-2 text-sm {{ $flashType === 'error' ? 'adm-badge-red' : 'adm-badge-green' }}">{{ $flash }}</div>
    @endif

    <div class="grid lg:grid-cols-2 gap-4">
        <div class="adm-card p-5 space-y-4">
            <div class="flex items-center justify-between">
                <div class="font-bold">{{ __('messages.admin.wa_qr_session') }}</div>
                <span class="adm-badge {{ $gw['status'] === 'connected' ? 'adm-badge-green' : ($gw['status'] === 'offline' ? 'adm-badge-red' : 'adm-badge-gray') }}">
                    {{ __('messages.admin.wa_status_' . $gw['status']) }}
                </span>
            </div>

            @if ($gw['status'] === 'connected')
                <div class="text-sm space-y-1">
                    <div><span class="text-muted">{{ __('messages.admin.phone') }}:</span> <span dir="ltr" class="font-mono">+{{ $gw['number'] }}</span></div>
                    @if ($gw['name'])<div><span class="text-muted">{{ __('messages.admin.name') }}:</span> {{ $gw['name'] }}</div>@endif
                </div>
                @can('whatsapp.update')
                    <button wire:click="disconnect" wire:confirm="{{ __('messages.admin.wa_confirm_disconnect') }}" class="adm-btn adm-btn-danger">{{ __('messages.admin.wa_disconnect') }}</button>
                @endcan
            @elseif ($gw['status'] === 'qr' && $gw['qr'])
                <div class="bg-white rounded-xl p-3 w-fit mx-auto"><img src="{{ $gw['qr'] }}" alt="QR" width="280" height="280"></div>
                <p class="text-xs text-muted text-center">{{ __('messages.admin.wa_scan_hint') }}</p>
            @elseif ($gw['status'] === 'offline')
                <p class="text-sm text-muted">{{ __('messages.admin.wa_gateway_offline') }}</p>
            @else
                <p class="text-sm text-muted">{{ $gw['status'] === 'connecting' ? __('messages.admin.wa_connecting') : __('messages.admin.wa_not_linked') }}</p>
                @can('whatsapp.update')
                    <button wire:click="connect" class="adm-btn adm-btn-primary">{{ __('messages.admin.wa_generate_qr') }}</button>
                @endcan
            @endif

            @if ($gw['status'] === 'connected')
                @can('whatsapp.update')
                    <form wire:submit="sendTest" class="flex gap-2 items-start pt-3 border-t border-line">
                        <div class="flex-1">
                            <input type="text" dir="ltr" wire:model="testPhone" placeholder="01012345678" class="adm-input w-full">
                            @error('testPhone') <p class="adm-error">{{ $message }}</p> @enderror
                        </div>
                        <button class="adm-btn adm-btn-ghost">{{ __('messages.admin.wa_send_test') }}</button>
                    </form>
                @endcan
            @endif
        </div>

        <div class="adm-card p-5 space-y-4">
            <div class="font-bold">{{ __('messages.admin.wa_usage') }}</div>
            <div class="grid grid-cols-3 gap-3 text-center">
                <div class="bg-subtle rounded-xl p-3"><div class="text-2xl font-bold">{{ $sentToday }}<span class="text-xs text-muted">/{{ $dailyLimit ?: '∞' }}</span></div><div class="text-xs text-muted">{{ __('messages.admin.wa_today') }}</div></div>
                <div class="bg-subtle rounded-xl p-3"><div class="text-2xl font-bold">{{ $sentHour }}<span class="text-xs text-muted">/{{ $hourlyLimit ?: '∞' }}</span></div><div class="text-xs text-muted">{{ __('messages.admin.wa_last_hour') }}</div></div>
                <div class="bg-subtle rounded-xl p-3"><div class="text-2xl font-bold">{{ $queued }}</div><div class="text-xs text-muted">{{ __('messages.admin.wa_queued') }}</div></div>
            </div>
        </div>
    </div>

    @can('whatsapp.update')
    <div class="adm-card p-5 space-y-4">
        <div class="font-bold">{{ __('messages.admin.wa_sending_settings') }}</div>
        <div class="grid sm:grid-cols-2 lg:grid-cols-4 gap-3">
            @foreach ([['dailyLimit', 'wa_daily_limit'], ['hourlyLimit', 'wa_hourly_limit'], ['minGap', 'wa_min_gap'], ['maxGap', 'wa_max_gap']] as [$field, $label])
                <div>
                    <label class="adm-label" for="f-{{ $field }}">{{ __('messages.admin.' . $label) }}</label>
                    <input id="f-{{ $field }}" type="number" readonly wire:model="{{ $field }}" class="adm-input w-full">
                    @error($field) <p class="adm-error">{{ $message }}</p> @enderror
                </div>
            @endforeach
        </div>
        <p class="text-xs text-muted">{{ __('messages.admin.wa_limits_hint') }}</p>
    </div>
    @endcan
</div>
