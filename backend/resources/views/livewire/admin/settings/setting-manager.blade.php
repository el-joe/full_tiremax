<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.settings') }}</h2>
    </div>

    @if ($groups->isEmpty())
        <div class="adm-card px-4 py-8 text-center text-muted">
            {{ __('messages.admin.no_data') }}
        </div>
    @else
        {{-- tabs: one per settings group, in a Swiper strip (drag, wheel, arrows; no scrollbar) --}}
        @php $rtl = app()->getLocale() === 'ar'; @endphp
        <div class="relative adm-card p-1.5 flex items-center gap-1">
            <button type="button" data-tabs-prev aria-label="{{ __('messages.admin.previous') }}"
                class="tabs-nav shrink-0 w-8 h-8 rounded-lg bg-subtle hover:bg-subtle text-ink flex items-center justify-center transition">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="{{ $rtl ? 'M9 6l6 6-6 6' : 'M15 6l-6 6 6 6' }}" /></svg>
            </button>
            <div class="swiper flex-1 min-w-0" wire:ignore.self data-tab-swiper dir="{{ $rtl ? 'rtl' : 'ltr' }}">
                <div class="swiper-wrapper" wire:ignore.self role="tablist">
                    @foreach ($groups->keys() as $groupKey)
                        <div class="swiper-slide !w-auto pe-1" data-active="{{ $tab === $groupKey ? '1' : '0' }}" wire:key="tab-btn-{{ $groupKey }}">
                            <button type="button" role="tab" wire:click="$set('tab', '{{ $groupKey }}')"
                                aria-selected="{{ $tab === $groupKey ? 'true' : 'false' }}"
                                class="px-4 py-2 rounded-xl text-sm font-bold whitespace-nowrap transition select-none {{ $tab === $groupKey ? 'bg-gold text-nav shadow-sm' : 'text-ink hover:bg-subtle hover:text-ink' }}">
                                {{ __('messages.admin.setting_groups.' . $groupKey) }}
                            </button>
                        </div>
                    @endforeach
                </div>
            </div>
            <button type="button" data-tabs-next aria-label="{{ __('messages.admin.next') }}"
                class="tabs-nav shrink-0 w-8 h-8 rounded-lg bg-subtle hover:bg-subtle text-ink flex items-center justify-center transition">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="{{ $rtl ? 'M15 6l-6 6 6 6' : 'M9 6l6 6-6 6' }}" /></svg>
            </button>
        </div>

        @php $groupKey = $tab; $groupSettings = $groups[$tab]; @endphp
        <div class="adm-card" role="tabpanel" wire:key="tab-{{ $groupKey }}">
            <div class="divide-y divide-line">
                @php
                    // hero: the media type select decides which media fields are shown
                    $mediaId = $groupSettings->firstWhere('key', 'hero_media_type')?->id;
                    $mediaType = $mediaId ? ($form[$mediaId]['value'] ?? 'image') : null;
                    $heroHidden = $mediaType === 'video' ? ['hero_image'] : ['hero_poster', 'hero_video', 'hero_video_url'];
                @endphp
                @foreach ($groupSettings as $setting)
                    @continue($mediaType !== null && in_array($setting->key, $heroHidden, true))
                    <div class="px-5 py-4 flex flex-col lg:flex-row lg:items-start gap-3">
                        <div class="lg:w-56 shrink-0 font-bold text-sm pt-2">
                            {{ __('messages.admin.setting_keys.' . $setting->key) }}
                        </div>

                        <div class="flex-1 min-w-0">
                            @if ($setting->is_translatable)
                                <div class="grid sm:grid-cols-2 gap-3">
                                    <div>
                                        <label class="adm-label" for="f-form.{{ $setting->id }}.ar">{{ __('messages.admin.arabic') }}</label>
                                        <input id="f-form.{{ $setting->id }}.ar" wire:model="form.{{ $setting->id }}.ar"
                                            class="adm-input w-full mt-1">
                                    </div>
                                    <div>
                                        <label class="adm-label" for="f-form.{{ $setting->id }}.en">{{ __('messages.admin.english') }}</label>
                                        <input id="f-form.{{ $setting->id }}.en" wire:model="form.{{ $setting->id }}.en"
                                            class="adm-input w-full mt-1">
                                    </div>
                                </div>
                            @elseif ($setting->cast === 'bool')
                                <label class="flex items-center gap-2 pt-2">
                                    <input type="checkbox" role="switch" wire:model="form.{{ $setting->id }}.value"
                                        class="adm-switch">
                                    {{ __('messages.admin.active') }}
                                </label>
                            @elseif ($setting->key === 'hero_media_type')
                                <x-admin.select wire:model.live="form.{{ $setting->id }}.value" :searchable="false" :nullable="false"
                                    :options="[['value' => 'image', 'label' => __('messages.admin.hero_type.image')], ['value' => 'video', 'label' => __('messages.admin.hero_type.video')]]" />
                            @elseif ($setting->cast === 'video')
                                <div class="space-y-2">
                                    @if (!empty($imageFiles[$setting->id]))
                                        <p class="text-xs text-gold-ink">{{ $imageFiles[$setting->id]->getClientOriginalName() }}</p>
                                    @elseif (!empty($form[$setting->id]['value']))
                                        <div class="relative inline-block">
                                            <video src="{{ asset('storage/' . $form[$setting->id]['value']) }}" class="h-24 rounded-lg border border-line" muted controls preload="metadata"></video>
                                            @can('settings.update')
                                                <button type="button" wire:click="removeImage({{ $setting->id }})" class="adm-remove">×</button>
                                            @endcan
                                        </div>
                                    @endif
                                    <input type="file" wire:model="imageFiles.{{ $setting->id }}" accept="video/mp4,video/webm"
                                        class="adm-file">
                                    <div wire:loading wire:target="imageFiles.{{ $setting->id }}" class="text-xs text-muted">{{ __('messages.admin.uploading') }}</div>
                                    <p class="text-xs text-muted">{{ __('messages.admin.hero_type.video_help') }}</p>
                                    @error("imageFiles.{$setting->id}") <p class="adm-error">{{ $message }}</p> @enderror
                                </div>
                            @elseif ($setting->cast === 'image')
                                <div class="flex items-start gap-4">
                                    @if (!empty($imageFiles[$setting->id]))
                                        <img src="{{ $imageFiles[$setting->id]->temporaryUrl() }}"
                                            class="w-16 h-16 rounded-lg object-cover border border-line">
                                    @elseif (!empty($form[$setting->id]['value']))
                                        <div class="relative">
                                            <img src="{{ asset('storage/' . $form[$setting->id]['value']) }}"
                                                class="w-16 h-16 rounded-lg object-cover border border-line">
                                            @can('settings.update')
<button type="button" wire:click="removeImage({{ $setting->id }})"
                                                class="adm-remove">×</button>
@endcan
                                        </div>
                                    @else
                                        <div
                                            class="w-16 h-16 rounded-lg bg-subtle border border-dashed border-muted flex items-center justify-center text-muted">
                                            <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                                                    d="M4 16l4-4 4 4 4-6 4 6" />
                                            </svg>
                                        </div>
                                    @endif
                                    <div class="flex-1">
                                        <input type="file" wire:model="imageFiles.{{ $setting->id }}" accept="image/*"
                                            class="adm-file">
                                        <p class="text-xs text-muted mt-1">{{ __('messages.admin.image_helper') }}</p>
                                        @error("imageFiles.{$setting->id}") <p class="adm-error">{{ $message }}</p> @enderror
                                    </div>
                                </div>
                            @else
                                {{-- secrets are masked on screen --}}
                                @php $secret = (bool) preg_match('/password|secret|token|api_key/', $setting->key); @endphp
                                {{-- secrets are masked; new-password + ignore hints stop browser password managers from autofilling saved logins --}}
                                <input wire:model="form.{{ $setting->id }}.value" name="setting_{{ $setting->key }}"
                                    type="{{ $secret ? 'password' : 'text' }}" autocomplete="{{ $secret ? 'new-password' : 'off' }}"
                                    data-lpignore="true" data-1p-ignore data-bwignore
                                    class="adm-input w-full">
                                @error("form.{$setting->id}.value") <p class="adm-error">{{ $message }}</p> @enderror
                            @endif
                        </div>

                    </div>
                @endforeach
            </div>

            {{-- single Save for the whole tab, stays visible while scrolling long tabs --}}
            @can('settings.update')
                <div class="sticky bottom-0 px-5 py-3 border-t border-line bg-surface backdrop-blur rounded-b-2xl flex items-center justify-end gap-3">
                    <span class="text-xs text-muted">{{ __('messages.admin.setting_groups.' . $groupKey) }}</span>
                    <button wire:click="saveGroup('{{ $groupKey }}')" wire:loading.attr="disabled" wire:target="saveGroup"
                        class="adm-btn adm-btn-primary">
                        <span wire:loading.remove wire:target="saveGroup">{{ __('messages.admin.save') }}</span>
                        <span wire:loading wire:target="saveGroup" aria-hidden="true">…</span>
                    </button>
                </div>
            @endcan
        </div>
    @endif
</div>
