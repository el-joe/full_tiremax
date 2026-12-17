@props(['title' => null])
<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}" dir="{{ app()->getLocale() === 'ar' ? 'rtl' : 'ltr' }}" class="h-full">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>{{ $title ? __($title) : __('messages.admin.dashboard') }} — Tire Max Iraq</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+Arabic:wght@400;500;600;700&display=swap" rel="stylesheet">
    {{-- before first paint, so a saved dark theme never flashes light --}}
    <script>document.documentElement.dataset.theme = localStorage.getItem('admin-theme') || 'light'</script>

    @vite(['resources/css/app.css', 'resources/js/app.js'])
    @livewireStyles

    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">

</head>

<body class="min-h-full antialiased">
    {{ $slot }}

    @livewireScripts
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.all.min.js"></script>
    <script>
        document.addEventListener('livewire:init', () => {
            Livewire.on('toast', ({ icon = 'success', title = '' } = {}) => {
                Swal.fire({
                    toast: true,
                    position: '{{ app()->getLocale() === 'ar' ? 'top-start' : 'top-end' }}',
                    icon, title,
                    showConfirmButton: false,
                    timer: 2500,
                    timerProgressBar: true,
                });
            });

            Livewire.on('confirm-delete', ({ id, message }) => {
                Swal.fire({
                    title: message || '{{ __('messages.admin.confirm_delete') }}',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonText: '{{ __('messages.admin.yes_delete') }}',
                    cancelButtonText: '{{ __('messages.admin.cancel') }}',
                }).then((res) => {
                    if (res.isConfirmed) {
                        Livewire.dispatch('delete-confirmed', { id });
                    }
                });
            });
        });

        @if (session('toast'))
            document.addEventListener('DOMContentLoaded', () => {
                Swal.fire({
                    toast: true,
                    position: '{{ app()->getLocale() === 'ar' ? 'top-start' : 'top-end' }}',
                    icon: '{{ session('toast.icon', 'success') }}',
                    title: @json(session('toast.title')),
                    showConfirmButton: false,
                    timer: 2500,
                });
            });
        @endif
    </script>
</body>

</html>