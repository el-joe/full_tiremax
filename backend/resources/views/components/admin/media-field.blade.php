{{-- one uploaded image or video: preview of the stored file, replace, remove --}}
@props(['label', 'model', 'file' => null, 'existing' => null, 'video' => false, 'remove' => null])
<div {{ $attributes }}>
    <label class="adm-label">{{ $label }}</label>
    <div class="mt-1 space-y-2">
        @if ($file)
            <p class="text-xs text-gold-ink">{{ $file->getClientOriginalName() }}</p>
        @elseif ($existing)
            <div class="relative inline-block">
                @if ($video)
                    <video src="{{ asset('storage/' . $existing) }}" class="h-24 rounded-lg border border-line" muted controls preload="metadata"></video>
                @else
                    <img src="{{ asset('storage/' . $existing) }}" alt="" class="w-20 h-20 rounded-lg object-cover border border-line">
                @endif
                @if ($remove)
                    <button type="button" wire:click="{{ $remove }}" class="adm-remove" aria-label="{{ __('messages.admin.delete') }}">×</button>
                @endif
            </div>
        @endif
        <input type="file" wire:model="{{ $model }}" accept="{{ $video ? 'video/mp4,video/webm' : 'image/png,image/jpeg,image/webp' }}" class="adm-file" aria-label="{{ $label }}">
        <div wire:loading wire:target="{{ $model }}" class="text-xs text-muted">{{ __('messages.admin.uploading') }}</div>
        <p class="text-xs text-muted">{{ $video ? __('messages.admin.media.video_help') : __('messages.admin.image_helper') }}</p>
        @error($model)<p class="adm-error">{{ $message }}</p>@enderror
    </div>
</div>
