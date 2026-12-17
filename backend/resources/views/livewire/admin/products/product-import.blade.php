@php
    $t = fn (string $k, array $r = []) => __('messages.admin.import.' . $k, $r);
    $stats = $summary['stats'] ?? null;
    $step = $result ? 4 : ($stats ? 3 : 2);
    $validCount = $stats ? $stats['create'] + $stats['update'] : 0;
@endphp
<div class="space-y-5" wire:key="import-root">
    <div class="flex items-start justify-between gap-3 flex-wrap">
        <div>
            <h2 class="text-2xl font-bold">{{ $t('title') }}</h2>
            <p class="text-xs text-muted mt-1 max-w-2xl">{{ $t('subtitle') }}</p>
        </div>
        <a href="{{ route('admin.products.index') }}" wire:navigate class="text-sm text-gold-ink hover:underline">{{ $t('view_products') }}</a>
    </div>

    {{-- steps --}}
    <ol class="grid grid-cols-2 lg:grid-cols-4 gap-2" aria-label="{{ $t('title') }}">
        @foreach ([1 => 'step_download', 2 => 'step_upload', 3 => 'step_review', 4 => 'step_confirm'] as $n => $label)
            <li class="flex items-center gap-3 bg-surface border {{ $n === $step ? 'border-gold/60' : 'border-line' }} rounded-xl px-3 py-2.5" @if ($n === $step) aria-current="step" @endif>
                <span class="w-7 h-7 rounded-full flex items-center justify-center text-xs font-bold shrink-0 {{ $n < $step ? 'adm-badge-green' : ($n === $step ? 'bg-gold text-nav' : 'bg-subtle text-muted') }}">
                    @if ($n < $step) ✓ @else {{ $n }} @endif
                </span>
                <span class="text-sm font-bold {{ $n === $step ? 'text-gold-ink' : 'text-ink' }}">{{ $t($label) }}</span>
            </li>
        @endforeach
    </ol>

    @if ($result)
        {{-- ── report ── --}}
        <div class="bg-surface border border-success/30 rounded-2xl p-6 space-y-4" data-testid="import-result">
            <div class="flex items-center gap-3">
                <span class="adm-icon-tile !bg-success/15 !text-success"><x-admin.icon name="check" :size="22" /></span>
                <div>
                    <h3 class="text-lg font-bold">{{ $t('done_title') }}</h3>
                    <p class="text-sm text-muted">{{ $t('done_text', ['created' => $result['created'], 'updated' => $result['updated'], 'skipped' => $result['skipped']]) }}</p>
                </div>
            </div>
            <div class="grid grid-cols-3 gap-3">
                @foreach ([['created', 'text-success'], ['updated', 'text-info'], ['skipped', 'text-ink']] as [$k, $c])
                    <div class="adm-well"><div class="text-xs text-muted">{{ $t($k) }}</div><div class="text-3xl font-bold {{ $c }}">{{ $result[$k] }}</div></div>
                @endforeach
            </div>
            @if (array_sum($result['new']))
                <div class="flex flex-wrap items-center gap-2 text-xs">
                    <span class="text-muted">{{ $t('will_create') }}:</span>
                    @foreach ([['brands', 'brands'], ['categories', 'categories'], ['options', 'width'], ['sizes', 'sizes']] as [$k, $label])
                        @if ($result['new'][$k] ?? 0)
                            <span class="adm-badge adm-badge-gray">{{ $result['new'][$k] }} · {{ $k === 'options' ? __('messages.admin.tire_specs.hint_short') : $t('related.' . $label) }}</span>
                        @endif
                    @endforeach
                </div>
            @endif
            <div class="flex flex-wrap gap-2 pt-1">
                <a href="{{ route('admin.products.index') }}" wire:navigate class="adm-btn adm-btn-primary">{{ $t('view_products') }}</a>
                @if ($errorsKey)
                    <button wire:click="downloadErrors" class="adm-btn adm-btn-ghost"><x-admin.icon name="download" :size="17" /> {{ $t('errors_download') }}</button>
                @endif
                <button wire:click="startOver" class="adm-btn adm-btn-ghost">{{ $t('import_another') }}</button>
            </div>
        </div>
    @else
        {{-- ── download + upload ── --}}
        <div class="grid lg:grid-cols-3 gap-4">
            <div class="adm-card p-5 flex flex-col gap-3">
                <h3 class="font-bold">{{ $t('download_title') }}</h3>
                <p class="text-xs text-muted leading-6 flex-1">{{ $t('download_text') }}</p>
                <div class="flex items-center gap-3 text-xs text-muted">
                    <span class="inline-flex items-center gap-1.5"><span class="w-3 h-3 rounded-sm bg-gold"></span>{{ $t('req_yes') }}</span>
                    <span class="inline-flex items-center gap-1.5"><span class="w-3 h-3 rounded-sm bg-line"></span>{{ $t('req_no') }}</span>
                </div>
                <button wire:click="downloadTemplate" wire:loading.attr="disabled" wire:target="downloadTemplate"
                    class="adm-btn adm-btn-primary"><x-admin.icon name="download" :size="17" /> {{ $t('download_btn') }}</button>
            </div>

            <div class="lg:col-span-2 adm-card p-5 space-y-3">
                <h3 class="font-bold">{{ $t('upload_title') }}</h3>
                <label x-data="{ drag: false }" @dragover.prevent="drag = true" @dragleave.prevent="drag = false" @drop.prevent="drag = false; $refs.input.files = $event.dataTransfer.files; $refs.input.dispatchEvent(new Event('change', { bubbles: true }))"
                    :class="drag ? 'border-gold bg-gold/10' : 'border-line hover:border-muted'"
                    class="flex flex-col items-center justify-center gap-1.5 border-2 border-dashed rounded-xl py-7 px-4 text-center cursor-pointer transition">
                    <svg class="w-9 h-9 text-gold-ink" fill="none" stroke="currentColor" stroke-width="1.6" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M4 16v2a2 2 0 002 2h12a2 2 0 002-2v-2M12 4v12m0-12l-4 4m4-4l4 4" /></svg>
                    <span class="text-sm font-bold">{{ $storedPath ? $t('choose_other') : $t('dropzone') }}</span>
                    <span class="text-xs text-muted">{{ $t('dropzone_hint', ['mb' => $maxKb / 1024, 'rows' => $maxRows]) }}</span>
                    <span wire:loading wire:target="file" class="text-xs text-gold-ink">{{ $t('uploading') }}</span>
                    <input x-ref="input" type="file" wire:model="file" accept=".xlsx,.xls,.csv" class="sr-only" data-testid="import-file">
                </label>
                @if ($fileError)
                    <div class="bg-danger/10 border border-danger/30 text-danger rounded-xl px-4 py-3 text-sm" role="alert" data-testid="import-file-error">{{ $fileError }}</div>
                @endif

                {{-- options (re-check the file when changed) --}}
                <div class="grid sm:grid-cols-2 gap-3 pt-1">
                    <div>
                        <label class="text-xs font-bold text-ink">{{ $t('mode_label') }}</label>
                        <div class="mt-1.5 inline-flex rounded-lg bg-subtle p-1 w-full">
                            @foreach (['upsert' => 'mode_upsert', 'create_only' => 'mode_create'] as $v => $label)
                                <button type="button" wire:click="$set('mode', '{{ $v }}')"
                                    class="flex-1 px-3 py-1.5 rounded-md text-xs font-bold transition {{ $mode === $v ? 'bg-gold text-nav' : 'text-ink hover:text-ink' }}">{{ $t($label) }}</button>
                            @endforeach
                        </div>
                        <p class="text-xs text-muted mt-1">{{ $t('mode_help') }}</p>
                    </div>
                    <div>
                        <label class="text-xs font-bold text-ink" for="default-stock">{{ $t('default_stock') }}</label>
                        <input id="default-stock" type="number" min="0" wire:model.live.debounce.600ms="defaultStock"
                            class="adm-input mt-1.5 w-full">
                        <p class="text-xs text-muted mt-1">{{ $t('default_stock_help') }}</p>
                    </div>
                </div>
            </div>
        </div>

        {{-- ── preview ── --}}
        @if ($stats)
            <div wire:loading.class="opacity-60" wire:target="mode,defaultStock" class="space-y-4" data-testid="import-preview">
                <div class="grid grid-cols-2 lg:grid-cols-4 gap-3">
                    @foreach ([['sum_rows', $stats['total'], 'text-ink'], ['sum_new', $stats['create'], 'text-success'], ['sum_update', $stats['update'] + $stats['skip'], 'text-info'], ['sum_errors', $stats['error'], $stats['error'] ? 'text-danger' : 'text-muted']] as [$k, $n, $c])
                        <div class="adm-card p-4"><div class="text-xs text-muted">{{ $t($k) }}</div><div class="text-3xl font-bold {{ $c }}" data-stat="{{ $k }}">{{ $n }}</div></div>
                    @endforeach
                </div>

                @if (! empty($summary['ignored']))
                    <div class="bg-warning/10 border border-warning/30 text-warning rounded-xl px-4 py-2.5 text-xs">{{ $t('ignored_columns', ['cols' => implode('، ', $summary['ignored'])]) }}</div>
                @endif

                @if (! empty($summary['related']))
                    <div class="adm-card p-4">
                        <div class="text-xs font-bold text-ink mb-2">{{ $t('will_create') }}</div>
                        <div class="flex flex-wrap gap-2">
                            @foreach ($summary['related'] as $type => $values)
                                @foreach (array_slice($values, 0, 12) as $v)
                                    <span class="adm-badge adm-badge-gray"><span class="text-muted">{{ $t('related.' . $type) }}:</span> <bdi dir="ltr">{{ $v }}</bdi></span>
                                @endforeach
                                @if (count($values) > 12)<span class="text-xs text-muted">+{{ count($values) - 12 }} {{ $t('related.' . $type) }}</span>@endif
                            @endforeach
                        </div>
                    </div>
                @endif

                <div class="adm-card overflow-hidden">
                    <div class="flex items-center justify-between gap-3 flex-wrap px-4 py-3 border-b border-line">
                        <h3 class="font-bold text-sm">{{ $t('preview_title') }}</h3>
                        <div class="inline-flex rounded-lg bg-subtle p-1 text-xs font-bold" role="tablist">
                            @foreach (['all' => 'filter_all', 'create' => 'filter_new', 'update' => 'filter_update', 'error' => 'filter_errors'] as $f => $label)
                                <button type="button" wire:click="setFilter('{{ $f }}')" role="tab" aria-selected="{{ $filter === $f ? 'true' : 'false' }}"
                                    class="adm-chip {{ $filter === $f ? 'is-on' : '' }}">{{ $t($label) }}</button>
                            @endforeach
                        </div>
                    </div>
                    <div class="overflow-x-auto">
                        <div class="adm-table-wrap"><table class="adm-table">
                            <thead>
                                <tr>
                                    <th>{{ $t('col_row') }}</th>
                                    <th>{{ \App\Services\ProductImport\ProductImportSchema::label('brand') }}</th>
                                    <th>{{ \App\Services\ProductImport\ProductImportSchema::label('pattern') }}</th>
                                    <th>{{ \App\Services\ProductImport\ProductImportSchema::label('size') }}</th>
                                    <th>{{ \App\Services\ProductImport\ProductImportSchema::label('origin') }}</th>
                                    <th>{{ \App\Services\ProductImport\ProductImportSchema::label('year') }}</th>
                                    <th>{{ \App\Services\ProductImport\ProductImportSchema::label('price') }}</th>
                                    <th>{{ $t('col_action') }}</th>
                                    <th>{{ $t('col_notes') }}</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse ($pageRows as $r)
                                    <tr class="{{ $r['action'] === 'error' ? 'bg-danger/5' : '' }}" wire:key="r-{{ $r['row'] }}">
                                        <td class="text-muted">{{ $r['row'] }}</td>
                                        <td class="font-bold text-ink">{{ $r['brand'] ?? '—' }}</td>
                                        <td>{{ $r['pattern'] ?? '—' }}</td>
                                        <td dir="ltr">{{ $r['size'] ?: '—' }}</td>
                                        <td>{{ $r['origin'] ?? '—' }}</td>
                                        <td>{{ $r['year'] ?? '—' }}</td>
                                        <td>{{ isset($r['price']) ? number_format($r['price']) : '—' }}</td>
                                        <td>
                                            <span class="adm-badge {{ ['create' => 'adm-badge-green', 'update' => 'adm-badge-blue', 'skip' => 'adm-badge-gray', 'error' => 'adm-badge-red'][$r['action']] }}">
                                                {{ $t('act_' . ($r['action'] === 'skip' ? 'update' : $r['action'])) }}{{ $r['action'] === 'skip' ? ' (=)' : '' }}
                                            </span>
                                        </td>
                                        <td class="text-xs max-w-md">
                                            @foreach ($r['errors'] as $m)<div class="text-danger">{{ $m }}</div>@endforeach
                                            @foreach ($r['warnings'] as $m)<div class="text-warning">{{ $m }}</div>@endforeach
                                        </td>
                                    </tr>
                                @empty
                                    <tr><td colspan="9"><x-admin.empty /></td></tr>
                                @endforelse
                            </tbody>
                        </table></div>
                    </div>
                    @if ($pages > 1)
                        <div class="flex items-center justify-between gap-3 px-4 py-3 border-t border-line text-xs text-muted">
                            <span>{{ $filteredCount }}</span>
                            <div class="flex gap-1">
                                <button wire:click="gotoPage({{ $page - 1 }})" @disabled($page <= 1) class="adm-btn adm-btn-ghost adm-btn-sm">‹</button>
                                <span class="px-3 py-1.5">{{ $page }} / {{ $pages }}</span>
                                <button wire:click="gotoPage({{ $page + 1 }})" @disabled($page >= $pages) class="adm-btn adm-btn-ghost adm-btn-sm">›</button>
                            </div>
                        </div>
                    @endif
                </div>

                <div class="flex flex-wrap items-center gap-2">
                    <button wire:click="import" wire:loading.attr="disabled" wire:target="import" @disabled($validCount === 0) data-testid="import-confirm"
                        class="adm-btn adm-btn-primary">
                        <span wire:loading.remove wire:target="import">{{ $t('import_btn', ['n' => $validCount]) }}</span>
                        <span wire:loading wire:target="import">{{ $t('importing') }}</span>
                    </button>
                    <button wire:click="startOver" class="adm-btn adm-btn-ghost">{{ $t('choose_other') }}</button>
                    @if ($validCount === 0)<span class="text-xs text-danger">{{ $t('nothing') }}</span>@endif
                </div>
            </div>
        @endif
    @endif
</div>
