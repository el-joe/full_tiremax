<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.services') }}</h2>
        <div class="flex gap-2 flex-wrap items-center">
            @can('services.create')
<button
                wire:click="openCreate" class="adm-btn adm-btn-primary">+
                {{ __('messages.admin.add_new') }}</button>
@endcan
        </div>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="activeFilter" :options="[['value' => '1', 'label' => __('messages.admin.active')], ['value' => '0', 'label' => __('messages.admin.inactive')]]" :searchable="false" placeholder="{{ __('messages.admin.all') }}" class="w-36" />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>{{ __('messages.admin.image') }}</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.duration') }}</th>
                    <th>{{ __('messages.admin.price') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $s)
                    <tr>
                        <td class="text-muted">{{ $s->id }}</td>
                        <td>
                            @if ($s->image)
                                <img src="{{ asset('storage/' . $s->image) }}" alt="{{ $s->name }}"
                                    class="w-10 h-10 rounded-lg object-cover">
                            @else
                                <div class="w-10 h-10 rounded-lg bg-subtle flex items-center justify-center text-muted">
                                    <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                            d="M4 16l4-4 4 4 4-6 4 6" />
                                    </svg>
                                </div>
                            @endif
                        </td>
                        <td class="font-bold">{{ $s->name }}</td>
                        <td>{{ $s->duration_minutes }} {{ __('messages.admin.min_unit') }}</td>
                        <td>{{ number_format($s->price) }} {{ __('messages.admin.currency') }}</td>
                        <td class="text-end"><div class="adm-actions">
                            @can('services.update')
<button wire:click="edit({{ $s->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('services.delete')
<button wire:click="confirmDelete({{ $s->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
    @if ($showForm)
        <div class="adm-overlay"
            wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-2xl space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}
                </h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div><label class="adm-label" for="f-form.translations.ar.name">{{ __('messages.admin.name_ar') }}</label><input id="f-form.translations.ar.name"
                            wire:model="form.translations.ar.name"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.en.name">{{ __('messages.admin.name_en') }}</label><input id="f-form.translations.en.name"
                            wire:model="form.translations.en.name"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.translations.ar.description">{{ __('messages.admin.description_ar') }}</label><textarea id="f-form.translations.ar.description"
                            wire:model="form.translations.ar.description"
                            class="adm-input w-full"
                            rows="2"></textarea></div>
                    <div><label class="adm-label" for="f-form.translations.en.description">{{ __('messages.admin.description_en') }}</label><textarea id="f-form.translations.en.description"
                            wire:model="form.translations.en.description"
                            class="adm-input w-full"
                            rows="2"></textarea></div>

                    {{-- Image upload --}}
                    <div class="sm:col-span-2">
                        <label class="adm-label">{{ __('messages.admin.image') }}</label>
                        <div class="mt-1 flex items-start gap-4">
                            {{-- Preview --}}
                            @if ($imageFile)
                                <img src="{{ $imageFile->temporaryUrl() }}"
                                    class="w-20 h-20 rounded-lg object-cover border border-line">
                            @elseif ($existingImage)
                                <div class="relative">
                                    <img src="{{ asset('storage/' . $existingImage) }}"
                                        class="w-20 h-20 rounded-lg object-cover border border-line">
                                    @can('services.update')
<button type="button" wire:click="removeImage"
                                        class="adm-remove">×</button>
@endcan
                                </div>
                            @else
                                <div
                                    class="w-20 h-20 rounded-lg bg-subtle border border-dashed border-muted flex items-center justify-center text-muted">
                                    <svg class="w-8 h-8" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                                            d="M4 16l4-4 4 4 4-6 4 6" />
                                    </svg>
                                </div>
                            @endif
                            <div class="flex-1">
                                <input type="file" wire:model="imageFile" accept="image/*"
                                    class="adm-file">
                                <p class="text-xs text-muted mt-1">{{ __('messages.admin.image_helper') }}</p>
                                @error('imageFile') <p class="adm-error">{{ $message }}</p> @enderror
                            </div>
                        </div>
                    </div>

                    @foreach (['ar', 'en'] as $loc)
                        <div><label class="adm-label" for="f-long-{{ $loc }}">{{ __('messages.admin.service_page.long_description') }} ({{ __('messages.admin.' . ($loc === 'ar' ? 'arabic' : 'english')) }})</label>
                            <textarea id="f-long-{{ $loc }}" wire:model="form.translations.{{ $loc }}.long_description" class="adm-input w-full" rows="4" @if ($loc === 'en') dir="ltr" @endif></textarea>
                            @error("form.translations.$loc.long_description")<p class="adm-error">{{ $message }}</p>@enderror</div>
                    @endforeach

                    <x-admin.media-field :label="__('messages.admin.media.video')" model="videoFile" :file="$videoFile" :existing="$existingVideo" :video="true" :remove="$editingId ? 'removeMedia(\'video\')' : null" />
                    <x-admin.media-field :label="__('messages.admin.media.poster')" model="posterFile" :file="$posterFile" :existing="$existingPoster" :remove="$editingId ? 'removeMedia(\'video_poster\')' : null" />

                    @foreach (['ar', 'en'] as $loc)
                        <fieldset class="space-y-2" wire:key="faqs-{{ $loc }}">
                            <legend class="adm-label">{{ __('messages.admin.service_page.faqs') }} ({{ __('messages.admin.' . ($loc === 'ar' ? 'arabic' : 'english')) }})</legend>
                            @foreach ($form['translations'][$loc]['faqs'] ?? [] as $i => $faq)
                                <div class="space-y-1 border border-line rounded-lg p-2" wire:key="faq-{{ $loc }}-{{ $i }}">
                                    <input wire:model="form.translations.{{ $loc }}.faqs.{{ $i }}.question" class="adm-input w-full" placeholder="{{ __('messages.admin.service_page.question') }}" aria-label="{{ __('messages.admin.service_page.question') }}">
                                    <textarea wire:model="form.translations.{{ $loc }}.faqs.{{ $i }}.answer" class="adm-input w-full" rows="2" placeholder="{{ __('messages.admin.service_page.answer') }}" aria-label="{{ __('messages.admin.service_page.answer') }}"></textarea>
                                    @error("form.translations.$loc.faqs.$i.question")<p class="adm-error">{{ $message }}</p>@enderror
                                    @error("form.translations.$loc.faqs.$i.answer")<p class="adm-error">{{ $message }}</p>@enderror
                                    <button type="button" wire:click="removeFaq('{{ $loc }}', {{ $i }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.delete') }}</button>
                                </div>
                            @endforeach
                            <button type="button" wire:click="addFaq('{{ $loc }}')" class="adm-btn adm-btn-ghost adm-btn-sm">+ {{ __('messages.admin.service_page.add_question') }}</button>
                        </fieldset>
                    @endforeach

                    <div><label class="adm-label" for="f-form.duration_minutes">{{ __('messages.admin.duration_minutes') }}</label><input id="f-form.duration_minutes" type="number"
                            wire:model="form.duration_minutes"
                            class="adm-input w-full"></div>
                    <div><label class="adm-label" for="f-form.price">{{ __('messages.admin.price') }}</label><input id="f-form.price" type="number" wire:model="form.price"
                            class="adm-input w-full"></div>
                    <label class="flex items-center gap-2 mt-6"><input type="checkbox" wire:model="form.is_active"
                            class="adm-check"> {{ __('messages.admin.active') }}</label>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)"
                        class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['services.create', 'services.update'])
<button wire:click="save"
                        class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>