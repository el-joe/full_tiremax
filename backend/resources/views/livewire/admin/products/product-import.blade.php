@php
    $t = fn (string $k, array $r = []) => __('messages.admin.import.' . $k, $r);
    $stats = $summary['stats'] ?? null;
    $step = $result ? 4 : ($stats ? 3 : 2);
    $validCount = $stats ? $stats['create'] + $stats['update'] : 0;
@endphp
<div class="space-y-5" wire:key="import-root">
    <div class="flex items-start justify-between gap-3 flex-wrap">
        <div>
            <h2 class="text-xl font-bold">{{ $t('title') }}</h2>
            <p class="text-xs text-stone-500 mt-1 max-w-2xl">{{ $t('subtitle') }}</p>
        </div>
        <a href="{{ route('admin.products.index') }}" wire:navigate class="text-sm text-yellow-500 hover:underline">{{ $t('view_products') }}</a>
    </div>

    {{-- steps --}}
    <ol class="grid grid-cols-2 lg:grid-cols-4 gap-2" aria-label="{{ $t('title') }}">
        @foreach ([1 => 'step_download', 2 => 'step_upload', 3 => 'step_review', 4 => 'step_confirm'] as $n => $label)
            <li class="flex items-center gap-3 bg-stone-900 border {{ $n === $step ? 'border-yellow-500/60' : 'border-stone-800' }} rounded-xl px-3 py-2.5" @if ($n === $step) aria-current="step" @endif>
                <span class="w-7 h-7 rounded-full flex items-center justify-center text-xs font-bold shrink-0 {{ $n < $step ? 'bg-emerald-500/20 text-emerald-400' : ($n === $step ? 'bg-yellow-500 text-stone-950' : 'bg-stone-800 text-stone-400') }}">
                    @if ($n < $step) ✓ @else {{ $n }} @endif
                </span>
                <span class="text-sm font-bold {{ $n === $step ? 'text-yellow-500' : 'text-stone-300' }}">{{ $t($label) }}</span>
            </li>
        @endforeach
    </ol>

    @if ($result)
        {{-- ── report ── --}}
        <div class="bg-stone-900 border border-emerald-500/30 rounded-2xl p-6 space-y-4" data-testid="import-result">
            <div class="flex items-center gap-3">
                <span class="w-10 h-10 rounded-full bg-emerald-500/20 text-emerald-400 flex items-center justify-center text-xl">✓</span>
                <div>
                    <h3 class="text-lg font-bold">{{ $t('done_title') }}</h3>
                    <p class="text-sm text-stone-400">{{ $t('done_text', ['created' => $result['created'], 'updated' => $result['updated'], 'skipped' => $result['skipped']]) }}</p>
                </div>
            </div>
            <div class="grid grid-cols-3 gap-3">
                @foreach ([['created', 'text-emerald-400'], ['updated', 'text-blue-400'], ['skipped', 'text-stone-300']] as [$k, $c])
                    <div class="bg-stone-800/60 rounded-xl p-4"><div class="text-xs text-stone-400">{{ $t($k) }}</div><div class="text-3xl font-extrabold {{ $c }}">{{ $result[$k] }}</div></div>
                @endforeach
            </div>
            @if (array_sum($result['new']))
                <div class="flex flex-wrap items-center gap-2 text-xs">
                    <span class="text-stone-400">{{ $t('will_create') }}:</span>
                    @foreach ([['brands', 'brands'], ['categories', 'categories'], ['options', 'width'], ['sizes', 'sizes']] as [$k, $label])
                        @if ($result['new'][$k] ?? 0)
                            <span class="px-2.5 py-1 rounded-full bg-stone-800 text-stone-200">{{ $result['new'][$k] }} · {{ $k === 'options' ? __('messages.admin.tire_specs.hint_short') : $t('related.' . $label) }}</span>
                        @endif
                    @endforeach
                </div>
            @endif
            <div class="flex flex-wrap gap-2 pt-1">
                <a href="{{ route('admin.products.index') }}" wire:navigate class="bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold px-5 py-2.5 rounded-lg text-sm">{{ $t('view_products') }}</a>
                @if ($errorsKey)
                    <button wire:click="downloadErrors" class="bg-stone-800 hover:bg-stone-700 text-stone-100 px-5 py-2.5 rounded-lg text-sm">⬇ {{ $t('errors_download') }}</button>
                @endif
                <button wire:click="startOver" class="bg-stone-800 hover:bg-stone-700 text-stone-100 px-5 py-2.5 rounded-lg text-sm">{{ $t('import_another') }}</button>
            </div>
        </div>
    @else
        {{-- ── download + upload ── --}}
        <div class="grid lg:grid-cols-3 gap-4">
            <div class="bg-stone-900 border border-stone-800 rounded-2xl p-5 flex flex-col gap-3">
                <h3 class="font-bold">{{ $t('download_title') }}</h3>
                <p class="text-xs text-stone-400 leading-6 flex-1">{{ $t('download_text') }}</p>
                <div class="flex items-center gap-3 text-[11px] text-stone-400">
                    <span class="inline-flex items-center gap-1.5"><span class="w-3 h-3 rounded-sm bg-yellow-400"></span>{{ $t('req_yes') }}</span>
                    <span class="inline-flex items-center gap-1.5"><span class="w-3 h-3 rounded-sm bg-gray-300"></span>{{ $t('req_no') }}</span>
                </div>
                <button wire:click="downloadTemplate" wire:loading.attr="disabled" wire:target="downloadTemplate"
                    class="bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold px-4 py-2.5 rounded-lg text-sm disabled:opacity-60">⬇ {{ $t('download_btn') }}</button>
            </div>

            <div class="lg:col-span-2 bg-stone-900 border border-stone-800 rounded-2xl p-5 space-y-3">
                <h3 class="font-bold">{{ $t('upload_title') }}</h3>
                <label x-data="{ drag: false }" @dragover.prevent="drag = true" @dragleave.prevent="drag = false" @drop.prevent="drag = false; $refs.input.files = $event.dataTransfer.files; $refs.input.dispatchEvent(new Event('change', { bubbles: true }))"
                    :class="drag ? 'border-yellow-500 bg-yellow-500/5' : 'border-stone-700 hover:border-stone-500'"
                    class="flex flex-col items-center justify-center gap-1.5 border-2 border-dashed rounded-xl py-7 px-4 text-center cursor-pointer transition">
                    <svg class="w-9 h-9 text-yellow-500" fill="none" stroke="currentColor" stroke-width="1.6" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M4 16v2a2 2 0 002 2h12a2 2 0 002-2v-2M12 4v12m0-12l-4 4m4-4l4 4" /></svg>
                    <span class="text-sm font-bold">{{ $storedPath ? $t('choose_other') : $t('dropzone') }}</span>
                    <span class="text-[11px] text-stone-500">{{ $t('dropzone_hint', ['mb' => $maxKb / 1024, 'rows' => $maxRows]) }}</span>
                    <span wire:loading wire:target="file" class="text-xs text-yellow-500">{{ $t('uploading') }}</span>
                    <input x-ref="input" type="file" wire:model="file" accept=".xlsx,.xls,.csv" class="sr-only" data-testid="import-file">
                </label>
                @if ($fileError)
                    <div class="bg-red-500/10 border border-red-500/30 text-red-300 rounded-xl px-4 py-3 text-sm" role="alert" data-testid="import-file-error">{{ $fileError }}</div>
                @endif

                {{-- options (re-check the file when changed) --}}
                <div class="grid sm:grid-cols-2 gap-3 pt-1">
                    <div>
                        <label class="text-xs font-bold text-stone-300">{{ $t('mode_label') }}</label>
                        <div class="mt-1.5 inline-flex rounded-lg bg-stone-800 p-1 w-full">
                            @foreach (['upsert' => 'mode_upsert', 'create_only' => 'mode_create'] as $v => $label)
                                <button type="button" wire:click="$set('mode', '{{ $v }}')"
                                    class="flex-1 px-3 py-1.5 rounded-md text-xs font-bold transition {{ $mode === $v ? 'bg-yellow-500 text-stone-950' : 'text-stone-300 hover:text-yellow-500' }}">{{ $t($label) }}</button>
                            @endforeach
                        </div>
                        <p class="text-[11px] text-stone-500 mt-1">{{ $t('mode_help') }}</p>
                    </div>
                    <div>
                        <label class="text-xs font-bold text-stone-300" for="default-stock">{{ $t('default_stock') }}</label>
                        <input id="default-stock" type="number" min="0" wire:model.live.debounce.600ms="defaultStock"
                            class="mt-1.5 w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        <p class="text-[11px] text-stone-500 mt-1">{{ $t('default_stock_help') }}</p>
                    </div>
                </div>
            </div>
        </div>

        {{-- ── preview ── --}}
        @if ($stats)
            <div wire:loading.class="opacity-60" wire:target="mode,defaultStock" class="space-y-4" data-testid="import-preview">
                <div class="grid grid-cols-2 lg:grid-cols-4 gap-3">
                    @foreach ([['sum_rows', $stats['total'], 'text-stone-100'], ['sum_new', $stats['create'], 'text-emerald-400'], ['sum_update', $stats['update'] + $stats['skip'], 'text-blue-400'], ['sum_errors', $stats['error'], $stats['error'] ? 'text-red-400' : 'text-stone-500']] as [$k, $n, $c])
                        <div class="bg-stone-900 border border-stone-800 rounded-2xl p-4"><div class="text-xs text-stone-400">{{ $t($k) }}</div><div class="text-3xl font-extrabold {{ $c }}" data-stat="{{ $k }}">{{ $n }}</div></div>
                    @endforeach
                </div>

                @if (! empty($summary['ignored']))
                    <div class="bg-amber-500/10 border border-amber-500/30 text-amber-200 rounded-xl px-4 py-2.5 text-xs">{{ $t('ignored_columns', ['cols' => implode('، ', $summary['ignored'])]) }}</div>
                @endif

                @if (! empty($summary['related']))
                    <div class="bg-stone-900 border border-stone-800 rounded-2xl p-4">
                        <div class="text-xs font-bold text-stone-300 mb-2">{{ $t('will_create') }}</div>
                        <div class="flex flex-wrap gap-2">
                            @foreach ($summary['related'] as $type => $values)
                                @foreach (array_slice($values, 0, 12) as $v)
                                    <span class="px-2.5 py-1 rounded-full bg-stone-800 text-stone-200 text-xs"><span class="text-stone-500">{{ $t('related.' . $type) }}:</span> <bdi dir="ltr">{{ $v }}</bdi></span>
                                @endforeach
                                @if (count($values) > 12)<span class="text-xs text-stone-500">+{{ count($values) - 12 }} {{ $t('related.' . $type) }}</span>@endif
                            @endforeach
                        </div>
                    </div>
                @endif

                <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
                    <div class="flex items-center justify-between gap-3 flex-wrap px-4 py-3 border-b border-stone-800">
                        <h3 class="font-bold text-sm">{{ $t('preview_title') }}</h3>
                        <div class="inline-flex rounded-lg bg-stone-800 p-1 text-xs font-bold" role="tablist">
                            @foreach (['all' => 'filter_all', 'create' => 'filter_new', 'update' => 'filter_update', 'error' => 'filter_errors'] as $f => $label)
                                <button type="button" wire:click="setFilter('{{ $f }}')" role="tab" aria-selected="{{ $filter === $f ? 'true' : 'false' }}"
                                    class="px-3 py-1.5 rounded-md transition {{ $filter === $f ? 'bg-yellow-500 text-stone-950' : 'text-stone-300 hover:text-yellow-500' }}">{{ $t($label) }}</button>
                            @endforeach
                        </div>
                    </div>
                    <div class="overflow-x-auto">
                        <table class="w-full text-sm">
                            <thead class="bg-stone-800/60 text-stone-300">
                                <tr>
                                    <th class="px-3 py-2.5 text-start">{{ $t('col_row') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ \App\Services\ProductImport\ProductImportSchema::label('brand') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ \App\Services\ProductImport\ProductImportSchema::label('pattern') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ \App\Services\ProductImport\ProductImportSchema::label('size') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ \App\Services\ProductImport\ProductImportSchema::label('origin') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ \App\Services\ProductImport\ProductImportSchema::label('year') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ \App\Services\ProductImport\ProductImportSchema::label('price') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ $t('col_action') }}</th>
                                    <th class="px-3 py-2.5 text-start">{{ $t('col_notes') }}</th>
                                </tr>
                            </thead>
                            <tbody class="divide-y divide-stone-800">
                                @forelse ($pageRows as $r)
                                    <tr class="{{ $r['action'] === 'error' ? 'bg-red-500/5' : '' }}" wire:key="r-{{ $r['row'] }}">
                                        <td class="px-3 py-2.5 text-stone-500">{{ $r['row'] }}</td>
                                        <td class="px-3 py-2.5 font-bold text-stone-100">{{ $r['brand'] ?? '—' }}</td>
                                        <td class="px-3 py-2.5">{{ $r['pattern'] ?? '—' }}</td>
                                        <td class="px-3 py-2.5" dir="ltr">{{ $r['size'] ?: '—' }}</td>
                                        <td class="px-3 py-2.5">{{ $r['origin'] ?? '—' }}</td>
                                        <td class="px-3 py-2.5">{{ $r['year'] ?? '—' }}</td>
                                        <td class="px-3 py-2.5">{{ isset($r['price']) ? number_format($r['price']) : '—' }}</td>
                                        <td class="px-3 py-2.5">
                                            <span class="px-2 py-0.5 rounded-full text-xs font-bold {{ ['create' => 'bg-emerald-500/20 text-emerald-400', 'update' => 'bg-blue-500/20 text-blue-400', 'skip' => 'bg-stone-700 text-stone-300', 'error' => 'bg-red-500/20 text-red-400'][$r['action']] }}">
                                                {{ $t('act_' . ($r['action'] === 'skip' ? 'update' : $r['action'])) }}{{ $r['action'] === 'skip' ? ' (=)' : '' }}
                                            </span>
                                        </td>
                                        <td class="px-3 py-2.5 text-xs max-w-md">
                                            @foreach ($r['errors'] as $m)<div class="text-red-300">{{ $m }}</div>@endforeach
                                            @foreach ($r['warnings'] as $m)<div class="text-amber-300">{{ $m }}</div>@endforeach
                                        </td>
                                    </tr>
                                @empty
                                    <tr><td colspan="9" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td></tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                    @if ($pages > 1)
                        <div class="flex items-center justify-between gap-3 px-4 py-3 border-t border-stone-800 text-xs text-stone-400">
                            <span>{{ $filteredCount }}</span>
                            <div class="flex gap-1">
                                <button wire:click="gotoPage({{ $page - 1 }})" @disabled($page <= 1) class="px-3 py-1.5 rounded-md bg-stone-800 disabled:opacity-40">‹</button>
                                <span class="px-3 py-1.5">{{ $page }} / {{ $pages }}</span>
                                <button wire:click="gotoPage({{ $page + 1 }})" @disabled($page >= $pages) class="px-3 py-1.5 rounded-md bg-stone-800 disabled:opacity-40">›</button>
                            </div>
                        </div>
                    @endif
                </div>

                <div class="flex flex-wrap items-center gap-2">
                    <button wire:click="import" wire:loading.attr="disabled" wire:target="import" @disabled($validCount === 0) data-testid="import-confirm"
                        class="bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold px-6 py-3 rounded-lg text-sm disabled:opacity-40 disabled:cursor-not-allowed">
                        <span wire:loading.remove wire:target="import">{{ $t('import_btn', ['n' => $validCount]) }}</span>
                        <span wire:loading wire:target="import">{{ $t('importing') }}</span>
                    </button>
                    <button wire:click="startOver" class="bg-stone-800 hover:bg-stone-700 text-stone-100 px-5 py-3 rounded-lg text-sm">{{ $t('choose_other') }}</button>
                    @if ($validCount === 0)<span class="text-xs text-red-300">{{ $t('nothing') }}</span>@endif
                </div>
            </div>
        @endif
    @endif
</div>
