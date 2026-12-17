<div class="relative" x-data="{ open: false }" @keydown.escape="open = false" @click.outside="open = false" wire:poll.60s>
    <button type="button" class="adm-icon-btn relative" @click="open = !open" :aria-expanded="open" aria-label="{{ __('messages.admin.alerts.title') }}">
        <x-admin.icon name="bell" :size="20" />
        @if ($unread)<span class="adm-count absolute top-0.5 end-0">{{ $unread > 99 ? '99+' : $unread }}</span>@endif
    </button>
    <div x-show="open" x-cloak x-transition.opacity.duration.150ms class="adm-pop end-0 max-sm:fixed max-sm:inset-x-3 max-sm:top-16 sm:w-88">
        <div class="flex items-center justify-between gap-3 px-4 py-3 border-b border-line">
            <span class="font-bold">{{ __('messages.admin.alerts.title') }}</span>
            @if ($unread)<button type="button" wire:click="readAll" class="adm-link text-xs">{{ __('messages.admin.alerts.read_all') }}</button>@endif
        </div>
        <div class="max-h-96 overflow-y-auto divide-y divide-line">
            @forelse ($alerts as $a)
                @php
                    $type = $a->data['type'] ?? '';
                    $problem = in_array($type, ['daftra_failed', 'daftra_pull_failed', 'jobs_failed', 'whatsapp_down'], true);
                @endphp
                <button type="button" wire:key="al-{{ $a->id }}" wire:click="open('{{ $a->id }}')" class="w-full text-start px-4 py-3 flex gap-3 hover:bg-subtle {{ $a->read_at ? 'opacity-60' : '' }}">
                    <span class="adm-icon-tile adm-icon-tile-sm {{ $problem ? 'is-danger' : '' }}"><x-admin.icon :size="16" :name="$problem ? 'alert' : ($type === 'new_booking' ? 'calendar' : 'cart')" /></span>
                    <span class="min-w-0 flex-1">
                        <span class="block text-sm font-bold">{{ __("messages.admin.alerts.types.$type.title", $a->data['params'] ?? []) }}</span>
                        <span class="block text-xs text-muted break-words">{{ __("messages.admin.alerts.types.$type.body", $a->data['params'] ?? []) }}</span>
                        <span class="block text-xs text-muted mt-1">{{ $a->created_at->diffForHumans() }}</span>
                    </span>
                </button>
            @empty
                <p class="px-4 py-8 text-center text-sm text-muted">{{ __('messages.admin.alerts.none') }}</p>
            @endforelse
        </div>
    </div>
</div>
