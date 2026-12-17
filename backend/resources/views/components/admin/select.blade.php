@props([
    'options'           => [],
    'multiple'          => false,
    'placeholder'       => __('messages.admin.select_placeholder'),
    'searchPlaceholder' => __('messages.admin.search_placeholder'),
    'searchable'        => true,
    'nullable'          => true,
    'value'             => null,
])
@php
    // Detect wire:model directive and extract the property path
    $wireModel = null;
    $isLive    = false;

    if ($attributes->has('wire:model.live')) {
        $wireModel = $attributes->get('wire:model.live');
        $isLive    = true;
    } elseif ($attributes->has('wire:model.lazy')) {
        $wireModel = $attributes->get('wire:model.lazy');
    } elseif ($attributes->has('wire:model')) {
        $wireModel = $attributes->get('wire:model');
    }

    // Attributes to forward to the root element (excludes wire:model* and our own props)
    $rootAttrs = $attributes->except([
        'wire:model',
        'wire:model.live',
        'wire:model.lazy',
    ]);
    // Alpine copies `options` once; a key that changes with them makes Livewire rebuild the
    // dropdown when they change (e.g. models after picking a make) instead of showing stale ones.
    if (! $rootAttrs->has('wire:key')) {
        $rootAttrs = $rootAttrs->merge(['wire:key' => 'sel-'.md5(($wireModel ?? '').json_encode($options))]);
    }
@endphp

<div
    {{ $rootAttrs->merge(['class' => 'relative']) }}
    x-data="{
        open: false,
        search: '',
        multiple: {{ $multiple ? 'true' : 'false' }},
        options: {{ Js::from($options) }},
        placeholder: @js($placeholder),

        @if ($wireModel)
        value: $wire.entangle(@js($wireModel)){{ $isLive ? '.live' : '' }},
        @else
        value: {{ Js::from($value ?? ($multiple ? [] : '')) }},
        @endif

        get displayLabel() {
            const vals = this.selectedValues
            if (!vals || !vals.length) return this.placeholder
            return vals.map(v => {
                const opt = this.options.find(o => String(o.value) === String(v))
                return opt ? opt.label : v
            }).join(', ')
        },

        get selectedValues() {
            if (Array.isArray(this.value)) return this.value
            if (this.value === null || this.value === '' || this.value === undefined) return []
            return [this.value]
        },

        get filtered() {
            if (!this.search) return this.options
            const q = this.search.toLowerCase()
            return this.options.filter(o => o.label.toLowerCase().includes(q))
        },

        isSelected(val) {
            return this.selectedValues.some(v => String(v) === String(val))
        },

        select(val) {
            if (this.multiple) {
                const vals = [...this.selectedValues]
                const idx  = vals.findIndex(v => String(v) === String(val))
                if (idx >= 0) vals.splice(idx, 1)
                else vals.push(val)
                this.value = vals
            } else {
                this.value = val
                this.open  = false
                this.search = ''
            }
            this.$dispatch('select-change', { value: this.value })
        },

        clear() {
            this.value = this.multiple ? [] : ''
            this.search = ''
            this.$dispatch('select-change', { value: this.value })
        },

        onOpen() {
            this.open = true
            @if ($searchable)
            this.$nextTick(() => this.$refs.searchInput?.focus())
            @endif
        },
    }"
    @click.outside="open = false; search = ''"
>
    {{-- ── Trigger button ─────────────────────────────────────────────── --}}
    <button
        type="button"
        @click="open ? (open = false) : onOpen()"
        aria-haspopup="listbox" :aria-expanded="open.toString()" aria-label="{{ $placeholder }}"
        class="adm-input flex w-full items-center justify-between gap-2 text-start"
        :class="{ 'is-open': open }"
    >
        <span
            x-text="displayLabel"
            class="truncate"
            :class="{ 'text-muted': !selectedValues.length }"
        ></span>

        <div class="flex items-center gap-1 shrink-0">
            {{-- Clear button --}}
            @if ($nullable || $multiple)
            <span
                x-show="selectedValues.length > 0"
                @click.stop="clear()"
                role="button" aria-label="{{ __('messages.admin.reset') }}"
                class="rounded p-0.5 text-muted hover:text-ink"
            >
                <x-admin.icon name="x" :size="14" />
            </span>
            @endif
            {{-- Chevron --}}
            <x-admin.icon name="chevron" :size="16" class="text-muted transition-transform duration-150" x-bind:class="open && 'rotate-180'" />
        </div>
    </button>

    {{-- ── Dropdown panel ──────────────────────────────────────────────── --}}
    <div
        x-show="open"
        x-transition:enter="transition ease-out duration-100"
        x-transition:enter-start="opacity-0 -translate-y-1 scale-[.98]"
        x-transition:enter-end="opacity-100 translate-y-0 scale-100"
        x-transition:leave="transition ease-in duration-75"
        x-transition:leave-start="opacity-100 translate-y-0 scale-100"
        x-transition:leave-end="opacity-0 -translate-y-1 scale-[.98]"
        style="display:none"
        @keydown.escape.stop="open = false" class="adm-pop inset-x-0 top-full !mt-1 min-w-44"
    >
        @if ($searchable)
        {{-- Search input --}}
        <div class="p-2 border-b border-line">
            <input
                type="text"
                x-ref="searchInput"
                x-model="search"
                @click.stop
                @keydown.escape.stop="open = false; search = ''"
                placeholder="{{ $searchPlaceholder }}"
                aria-label="{{ $searchPlaceholder }}" class="adm-input !min-h-9 w-full"
            >
        </div>
        @endif

        {{-- Options list --}}
        <div class="max-h-60 overflow-y-auto py-1" role="listbox">

            {{-- Nullable blank option --}}
            @if ($nullable)
            <button
                type="button"
                @click="clear(); open = false"
                class="w-full flex items-center px-3 py-2 text-sm text-start hover:bg-subtle"
                :class="isSelected('') || !selectedValues.length ? 'font-semibold' : 'text-muted'"
            >
                <span>{{ $placeholder }}</span>
            </button>
            @endif

            <template x-for="opt in filtered" :key="opt.value">
                <button
                    type="button"
                    role="option" :aria-selected="isSelected(opt.value).toString()"
                    @click="select(opt.value)"
                    class="w-full flex items-center gap-2 px-3 py-2 text-sm text-start hover:bg-subtle"
                    :class="isSelected(opt.value) ? 'bg-gold/15 font-semibold' : ''"
                >
                    {{-- Checkbox (multiple mode) --}}
                    <span
                        x-show="multiple"
                        class="w-4 h-4 border rounded flex items-center justify-center shrink-0 transition-colors"
                        :class="isSelected(opt.value) ? 'border-gold bg-gold text-nav' : 'border-muted'"
                    >
                        <x-admin.icon name="check" :size="12" stroke-width="3" x-show="isSelected(opt.value)" />
                    </span>

                    <span x-text="opt.label" class="flex-1 truncate"></span>
                    <x-admin.icon name="check" :size="16" class="text-gold-ink" x-show="!multiple && isSelected(opt.value)" />
                </button>
            </template>

            {{-- Empty state --}}
            <div
                x-show="filtered.length === 0"
                class="px-3 py-5 text-sm text-muted text-center"
            >
                {{ __('messages.admin.no_results') }}
            </div>
        </div>

        @if ($multiple)
        {{-- Multiple footer --}}
        <div class="px-3 py-2 border-t border-line flex items-center justify-between">
            <span x-text="selectedValues.length + ' ' + @js(__('messages.admin.selected'))" class="text-xs text-muted"></span>
            <button
                type="button"
                @click="open = false"
                class="adm-link text-xs"
            >{{ __('messages.admin.done') }}</button>
        </div>
        @endif
    </div>
</div>
