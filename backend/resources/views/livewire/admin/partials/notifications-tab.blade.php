{{-- expects: $emailLogs, $waLogs, $canResend --}}
@php $badge = fn ($s) => match ($s) { 'sent' => 'adm-badge-green', 'failed' => 'adm-badge-red', default => 'adm-badge-gray' }; @endphp
<div class="space-y-5 text-sm">
    <div>
        <h4 class="font-bold text-ink mb-2">{{ __('messages.admin.email') }}</h4>
        <div class="bg-subtle rounded-lg divide-y divide-line">
            @forelse ($emailLogs as $l)
                <div class="p-3 flex items-center justify-between gap-3">
                    <div class="min-w-0">
                        <div class="font-mono text-xs">{{ $l->event }} <span class="text-muted">· {{ $l->locale }}</span></div>
                        <div class="text-xs text-muted truncate">{{ $l->recipient }} · <bdi dir="ltr">{{ $l->created_at->format('Y-m-d H:i') }}</bdi></div>
                        @if ($l->error)<div class="text-xs text-danger truncate">{{ $l->error }}</div>@endif
                    </div>
                    <div class="flex items-center gap-2 shrink-0">
                        <span class="adm-badge {{ $badge($l->status) }}">{{ $l->status }}</span>
                        @if ($canResend)
                            <button wire:click="resendNotification('email', {{ $l->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.resend') }}</button>
                        @endif
                    </div>
                </div>
            @empty
                <div class="p-3 text-muted text-xs">{{ __('messages.admin.no_emails') }}</div>
            @endforelse
        </div>
    </div>
    <div>
        <h4 class="font-bold text-ink mb-2">{{ __('messages.admin.whatsapp_label') }}</h4>
        <div class="bg-subtle rounded-lg divide-y divide-line">
            @forelse ($waLogs as $l)
                <div class="p-3 flex items-center justify-between gap-3">
                    <div class="min-w-0">
                        <div class="font-mono text-xs">{{ $l->template_key ?? optional($l->template)->key }} <span class="text-muted">· {{ $l->locale }}</span></div>
                        <div class="text-xs text-muted truncate"><bdi dir="ltr">{{ $l->phone }}</bdi> · <bdi dir="ltr">{{ $l->created_at->format('Y-m-d H:i') }}</bdi></div>
                        @if (!empty($l->response['error']))<div class="text-xs text-danger truncate">{{ $l->response['error'] }}</div>@endif
                    </div>
                    <div class="flex items-center gap-2 shrink-0">
                        <span class="adm-badge {{ $badge($l->status) }}">{{ $l->status }}</span>
                        @if ($canResend)
                            <button wire:click="resendNotification('whatsapp', {{ $l->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.resend') }}</button>
                        @endif
                    </div>
                </div>
            @empty
                <div class="p-3 text-muted text-xs">{{ __('messages.admin.no_whatsapp_messages') }}</div>
            @endforelse
        </div>
    </div>
</div>
