<div class="space-y-5">
    <x-admin.page-header :title="__('messages.admin.reports')" :subtitle="__('messages.admin.reports_page.subtitle')">
        <button type="button" wire:click="export" class="adm-btn adm-btn-ghost"><x-admin.icon name="download" /> {{ __('messages.admin.reports_page.export') }}</button>
    </x-admin.page-header>

    <div class="flex flex-wrap items-center justify-between gap-3">
        <div class="adm-tabs" role="tablist">
            @foreach (\App\Livewire\Admin\Reports\ReportManager::TABS as $k)
                @continue($k === 'revenue' && ! $money)
                <button type="button" role="tab" aria-selected="{{ $active === $k ? 'true' : 'false' }}" wire:click="$set('tab', '{{ $k }}')" class="adm-tab">{{ __("messages.admin.reports_page.tabs.$k") }}</button>
            @endforeach
        </div>
        <div class="flex flex-wrap items-center gap-2">
            @foreach ([7, 30, 90] as $d)
                <button type="button" wire:click="preset({{ $d }})" class="adm-btn adm-btn-ghost">{{ __('messages.admin.reports_page.last_days', ['n' => $d]) }}</button>
            @endforeach
            <x-admin.date-range />
        </div>
    </div>

    <div class="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
        @foreach ($cards as $key => $value)
            <div class="adm-card p-4 sm:p-5">
                <div class="text-sm text-muted">{{ __("messages.admin.reports_page.cards.$key") }}</div>
                <div class="mt-1 text-2xl font-extrabold tabular-nums">{{ number_format($value) }}@if (is_float($value)) <span class="text-sm font-bold text-muted">{{ __('messages.admin.currency') }}</span>@endif</div>
            </div>
        @endforeach
    </div>
    @if ($active === 'revenue') <p class="text-xs text-muted">{{ __('messages.admin.reports_page.profit_note') }}</p> @endif

    @isset($series)
        <section class="adm-card p-5">
            <h3 class="font-bold mb-4">{{ __("messages.admin.reports_page.series.$active") }}</h3>
            <x-admin.bars :series="$series" :label="__('messages.admin.reports_page.series.' . $active)" />
        </section>
    @endisset

    <div class="grid xl:grid-cols-2 gap-5 items-start">
        @foreach ($tables as $key => $table)
            <section class="adm-card overflow-hidden">
                <h3 class="font-bold px-5 py-4 border-b border-line">{{ __("messages.admin.reports_page.$key") }}</h3>
                @if ($table['rows']->isEmpty())
                    <x-admin.empty icon="chart" />
                @else
                    <div class="overflow-x-auto"><table class="adm-table">
                        <thead><tr>@foreach (array_keys($table['rows']->first()) as $c)<th class="{{ in_array($c, ['name', 'sku', 'phone'], true) ? '' : 'text-end' }}">{{ __("messages.admin.reports_page.cols.$c") }}</th>@endforeach</tr></thead>
                        <tbody>
                            @foreach ($table['rows'] as $row)
                                <tr>@foreach ($row as $c => $v)
                                    <td class="{{ $c === 'name' ? 'font-bold' : (in_array($c, ['sku', 'phone'], true) ? 'text-muted' : 'text-end tabular-nums') }}">
                                        @if (in_array($c, ['sku', 'phone'], true))<bdi dir="ltr">{{ $v }}</bdi>@else{{ is_string($v) && !is_numeric($v) || $c === 'name' ? $v : number_format((float) $v) }}@endif</td>
                                @endforeach</tr>
                            @endforeach
                        </tbody>
                    </table></div>
                @endif
            </section>
        @endforeach
    </div>
</div>
