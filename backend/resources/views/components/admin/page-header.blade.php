@props(['title', 'subtitle' => null])
<div class="flex items-center justify-between gap-3 flex-wrap">
    <div class="min-w-0">
        <h2 class="text-xl sm:text-2xl font-extrabold tracking-tight">{{ $title }}</h2>
        @if ($subtitle)<p class="text-sm text-muted mt-1">{{ $subtitle }}</p>@endif
    </div>
    @if (trim($slot))<div class="flex gap-2 flex-wrap items-center">{{ $slot }}</div>@endif
</div>
