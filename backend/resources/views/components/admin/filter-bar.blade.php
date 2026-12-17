@props([
    'active' => false,
    'total' => null,
    'search' => true,
    'perPage' => true,
])
<div {{ $attributes->merge(['class' => 'adm-card flex flex-wrap items-center gap-2 p-3']) }} x-data="{ more: false }" data-filter-bar>
    @if ($search)
        <div class="relative w-full sm:w-64">
            <x-admin.icon name="search" :size="17" class="pointer-events-none absolute start-3 top-1/2 -translate-y-1/2 text-muted" />
            <input type="search" wire:model.live.debounce.400ms="search" placeholder="{{ __('messages.admin.search') }}" aria-label="{{ __('messages.admin.search') }}" class="adm-input w-full !ps-9">
        </div>
    @endif
    @if (trim($slot))
        {{-- on small screens the filters open on demand --}}
        <button type="button" class="adm-btn adm-btn-ghost lg:hidden" @click="more = !more" :aria-expanded="more.toString()"><x-admin.icon name="filter" :size="17" /> {{ __('messages.admin.ui.filters') }}</button>
        <div class="contents max-lg:hidden" :class="more && 'max-lg:!contents'">{{ $slot }}</div>
    @endif
    @if ($active)
        <button type="button" wire:click="resetFilters" class="adm-btn adm-btn-ghost"><x-admin.icon name="restore" :size="16" /> {{ __('messages.admin.reset') }}</button>
    @endif
    <div class="ms-auto flex items-center gap-3">
        <span wire:loading.delay class="text-xs text-muted" role="status">{{ __('messages.admin.loading') }}</span>
        @if (! is_null($total))
            <span class="text-sm text-muted">{{ __('messages.admin.results_count', ['count' => $total]) }}</span>
        @endif
        @if ($perPage)
            <select wire:model.live="perPage" title="{{ __('messages.admin.per_page') }}" aria-label="{{ __('messages.admin.per_page') }}" class="adm-input">
                @foreach (\App\Livewire\Concerns\WithCrudListOptions::PER_PAGE as $n)
                    <option value="{{ $n }}">{{ $n }}</option>
                @endforeach
            </select>
        @endif
    </div>
</div>
