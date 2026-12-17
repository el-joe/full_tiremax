@props(['series', 'label'])
{{-- single-series columns; every column carries its exact value for hover, keyboard and screen readers --}}
@php $max = max(1, ...array_values($series) ?: [1]); $n = count($series); $step = max(1, (int) ceil($n / 8)); @endphp
<figure class="adm-bars" role="img" aria-label="{{ $label }}: {{ number_format(array_sum($series)) }}">
    <div class="adm-bars-max">{{ number_format($max) }}</div>
    <div class="adm-bars-plot" dir="ltr">
        @foreach ($series as $x => $v)
            <div class="adm-bar" tabindex="0" title="{{ $x }}: {{ number_format($v) }}"><span style="height: {{ $v > 0 ? max(2, round($v / $max * 100, 1)) : 0 }}%"></span></div>
        @endforeach
    </div>
    <div class="adm-bars-x" dir="ltr">
        @foreach (array_keys($series) as $i => $x)
            @if ($i % $step === 0)<span>{{ strlen($x) > 7 ? substr($x, 5) : $x }}</span>@endif
        @endforeach
    </div>
</figure>
