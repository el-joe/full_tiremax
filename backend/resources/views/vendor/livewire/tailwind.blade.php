@php
    $name = $paginator->getPageName();
    $scroll = ($scrollTo ?? 'body') !== false ? "(\$el.closest('" . ($scrollTo ?? 'body') . "') || document.querySelector('" . ($scrollTo ?? 'body') . "')).scrollIntoView()" : '';
@endphp
<div>
    @if ($paginator->hasPages())
        <nav aria-label="{{ __('messages.admin.ui.pages') }}" class="flex items-center justify-between gap-3 flex-wrap">
            <p class="text-sm text-muted">{{ __('messages.admin.ui.page_range', ['from' => $paginator->firstItem(), 'to' => $paginator->lastItem(), 'total' => $paginator->total()]) }}</p>
            <div class="flex items-center gap-1">
                <button type="button" wire:click="previousPage('{{ $name }}')" x-on:click="{{ $scroll }}" @disabled($paginator->onFirstPage()) class="adm-icon-btn" aria-label="{{ __('messages.admin.ui.prev') }}"><x-admin.icon name="chevron" :size="18" class="rotate-90 rtl:-rotate-90" /></button>
                @foreach ($elements as $element)
                    @if (is_string($element))
                        <span class="px-1 text-muted hidden sm:inline">{{ $element }}</span>
                    @else
                        @foreach ($element as $page => $url)
                            <button type="button" wire:key="p-{{ $name }}-{{ $page }}" wire:click="gotoPage({{ $page }}, '{{ $name }}')" x-on:click="{{ $scroll }}" @if ($page == $paginator->currentPage()) aria-current="page" @endif
                                class="adm-page {{ $page == $paginator->currentPage() ? 'is-on' : 'max-sm:hidden' }}">{{ $page }}</button>
                        @endforeach
                    @endif
                @endforeach
                <button type="button" wire:click="nextPage('{{ $name }}')" x-on:click="{{ $scroll }}" @disabled(! $paginator->hasMorePages()) class="adm-icon-btn" aria-label="{{ __('messages.admin.ui.next') }}"><x-admin.icon name="chevron" :size="18" class="-rotate-90 rtl:rotate-90" /></button>
            </div>
        </nav>
    @endif
</div>
