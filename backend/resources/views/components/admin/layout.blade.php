@props(['title' => null])
<x-admin.base :title="$title">
    <div x-data="{ nav: false }" @keydown.escape.window="nav = false" class="min-h-screen lg:ps-66">
        @include('admin.partials.sidebar')
        @include('admin.partials.topbar')
        <main class="mx-auto max-w-[100rem] px-4 py-6 sm:px-6">
            {{ $slot }}
        </main>
    </div>
</x-admin.base>
