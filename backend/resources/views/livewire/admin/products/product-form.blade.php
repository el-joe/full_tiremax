<div class="space-y-6">
    <div class="flex items-center justify-between">
        <h2 class="text-2xl font-bold">{{ $productId ? __('messages.admin.edit') : __('messages.admin.add_new') }} –
            {{ __('messages.admin.products') }}</h2>
        <a href="{{ route('admin.products.index') }}" class="text-sm text-muted hover:text-ink">{{ __('messages.admin.back') }}</a>
    </div>

    <form wire:submit="save" class="space-y-6">
        <div class="adm-card p-5 grid sm:grid-cols-3 gap-4">
            <div>
                <label class="adm-label">{{ __('messages.admin.type') }}</label>
                <x-admin.select
                    wire:model.live="form.type"
                    :options="[['value' => 'tire', 'label' => __('messages.admin.tire')], ['value' => 'battery', 'label' => __('messages.admin.battery')], ['value' => 'accessory', 'label' => __('messages.admin.accessory')]]"
                    :searchable="false"
                    :nullable="false"
                    placeholder="{{ __('messages.admin.select_type') }}"
                />
            </div>
            <div><label class="adm-label" for="f-form.sku">{{ __('messages.admin.sku') }}</label><input dir="ltr" id="f-form.sku" wire:model="form.sku"
                    class="adm-input w-full">@error('form.sku')
                    <p class="adm-error">{{ $message }}</p>@enderror</div>
            <div>
                <label class="adm-label">{{ __('messages.admin.brand') }}</label>
                <x-admin.select
                    wire:model="form.brand_id"
                    :options="$brands->map(fn($b) => ['value' => $b->id, 'label' => $b->name])->all()"
                    placeholder="—"
                />
                @error('form.brand_id')<p class="adm-error">{{ $message }}</p>@enderror
            </div>
            <div>
                <label class="adm-label">{{ __('messages.admin.category') }}</label>
                <x-admin.select
                    wire:model="form.category_id"
                    :options="$categories->map(fn($c) => ['value' => $c->id, 'label' => $c->name])->all()"
                    placeholder="—"
                />
            </div>
            <div><label class="adm-label" for="f-form.manufacture_year">{{ __('messages.admin.manufacture_year') }}</label><input id="f-form.manufacture_year" type="number"
                    wire:model="form.manufacture_year"
                    class="adm-input w-full"></div>
            <div><label class="adm-label" for="f-form.installation_minutes">{{ __('messages.admin.marketing.installation_minutes') }}</label><input id="f-form.installation_minutes" type="number" min="1"
                    wire:model="form.installation_minutes"
                    class="adm-input w-full">@error('form.installation_minutes')<p class="adm-error">{{ $message }}</p>@enderror</div>
        </div>

        {{-- expert rating / sales / views: fully admin controlled, shown on the product page apart from customer ratings --}}
        <div class="adm-card p-5 space-y-4">
            <div><h3 class="font-bold text-ink">{{ __('messages.admin.marketing.title') }}</h3>
                <p class="text-xs text-muted">{{ __('messages.admin.marketing.hint') }}</p></div>
            <div class="grid sm:grid-cols-3 gap-4">
                @foreach ([['expert_rating', 'show_expert_rating', '0.1'], ['virtual_sales_count', 'show_sales_count', '1'], ['virtual_views_count', 'show_views_count', '1']] as [$field, $flag, $step])
                    <div class="space-y-2">
                        <label class="adm-label" for="f-{{ $field }}">{{ __('messages.admin.marketing.' . $field) }}</label>
                        <input id="f-{{ $field }}" type="number" min="0" step="{{ $step }}" wire:model="form.{{ $field }}" class="adm-input w-full">
                        @error("form.$field")<p class="adm-error">{{ $message }}</p>@enderror
                        <label class="flex items-center gap-2 text-sm cursor-pointer"><input type="checkbox" role="switch" class="adm-switch" wire:model="form.{{ $flag }}"> {{ __('messages.admin.marketing.show') }}</label>
                    </div>
                @endforeach
            </div>
            <div class="grid sm:grid-cols-2 gap-4">
                @foreach (['ar' => 'rtl', 'en' => 'ltr'] as $loc => $dir)
                    <div><label class="adm-label" for="f-form.translations.{{ $loc }}.usage_notes">{{ __("messages.admin.marketing.expert_note_$loc") }}</label>
                        <textarea id="f-form.translations.{{ $loc }}.usage_notes" rows="2" dir="{{ $dir }}" wire:model="form.translations.{{ $loc }}.usage_notes" class="adm-input w-full"></textarea></div>
                @endforeach
            </div>
        </div>

        <div class="adm-card p-5 grid sm:grid-cols-2 gap-4">
            <h3 class="sm:col-span-2 font-bold text-ink">{{ __('messages.admin.names_description') }}</h3>
            <div><label class="adm-label" for="f-form.translations.ar.name">{{ __('messages.admin.name_ar') }}</label><input id="f-form.translations.ar.name" wire:model="form.translations.ar.name"
                    class="adm-input w-full">@error('form.translations.ar.name')
                    <p class="adm-error">{{ $message }}</p>@enderror</div>
            <div><label class="adm-label" for="f-form.translations.en.name">{{ __('messages.admin.name_en') }}</label><input id="f-form.translations.en.name" wire:model="form.translations.en.name"
                    class="adm-input w-full">@error('form.translations.en.name')
                    <p class="adm-error">{{ $message }}</p>@enderror</div>
            {{-- per-product card strips: red + yellow, empty = hidden --}}
            <div class="sm:col-span-2 grid grid-cols-1 sm:grid-cols-2 gap-3 rounded-lg border border-line p-3">
                <p class="sm:col-span-2 text-xs text-muted">{{ __('messages.admin.card_strips_help') }}</p>
                @foreach (['promo_red' => '#D32F2F', 'promo_yellow' => '#FFB300'] as $k => $dot)
                    @foreach (['ar', 'en'] as $loc)
                        <div><label class="text-xs text-muted flex items-center gap-2"><span class="inline-block w-3 h-3 rounded-full" style="background: {{ $dot }}"></span>{{ __("messages.admin.{$k}_{$loc}") }}</label>
                            <input wire:model="form.translations.{{ $loc }}.{{ $k }}" maxlength="80" dir="{{ $loc === 'ar' ? 'rtl' : 'ltr' }}"
                                placeholder="{{ __("messages.admin.{$k}_placeholder_{$loc}") }}"
                                class="adm-input w-full">
                            @error("form.translations.{$loc}.{$k}")<p class="adm-error">{{ $message }}</p>@enderror</div>
                    @endforeach
                @endforeach
            </div>
            <div><label class="adm-label" for="f-form.translations.ar.short_description">{{ __('messages.admin.short_desc_ar') }}</label><textarea id="f-form.translations.ar.short_description"
                    wire:model="form.translations.ar.short_description" rows="2"
                    class="adm-input w-full"></textarea></div>
            <div><label class="adm-label" for="f-form.translations.en.short_description">{{ __('messages.admin.short_desc_en') }}</label><textarea id="f-form.translations.en.short_description"
                    wire:model="form.translations.en.short_description" rows="2"
                    class="adm-input w-full"></textarea></div>
            <div><label class="adm-label" for="f-form.translations.ar.description">{{ __('messages.admin.description_ar') }}</label><textarea id="f-form.translations.ar.description"
                    wire:model="form.translations.ar.description" rows="8"
                    class="adm-input w-full"></textarea><p class="mt-1 text-xs text-gray-500">{{ __('messages.admin.description_hint') }}</p></div>
            <div><label class="adm-label" for="f-form.translations.en.description">{{ __('messages.admin.description_en') }}</label><textarea id="f-form.translations.en.description"
                    wire:model="form.translations.en.description" rows="8"
                    class="adm-input w-full"></textarea><p class="mt-1 text-xs text-gray-500">{{ __('messages.admin.description_hint') }}</p></div>
            <div><label class="adm-label" for="f-form.translations.ar.pattern_name">{{ __('messages.admin.pattern_ar') }}</label><input id="f-form.translations.ar.pattern_name"
                    wire:model="form.translations.ar.pattern_name"
                    class="adm-input w-full"></div>
            <div><label class="adm-label" for="f-form.translations.en.pattern_name">{{ __('messages.admin.pattern_en') }}</label><input id="f-form.translations.en.pattern_name"
                    wire:model="form.translations.en.pattern_name"
                    class="adm-input w-full"></div>
        </div>

        <div class="adm-card p-5 grid sm:grid-cols-4 gap-4">
            <h3 class="sm:col-span-4 font-bold text-ink">{{ __('messages.admin.pricing_stock') }}</h3>
            <div><label class="adm-label" for="f-form.price">{{ __('messages.admin.price') }}</label><input id="f-form.price" type="number" wire:model="form.price"
                    class="adm-input w-full">@error('form.price')
                    <p class="adm-error">{{ $message }}</p>@enderror</div>
            <div><label class="adm-label" for="f-form.sale_price">{{ __('messages.admin.sale_price') }}</label><input id="f-form.sale_price" type="number"
                    wire:model="form.sale_price"
                    class="adm-input w-full"></div>
            @can('products.view_cost')
            <div><label class="adm-label" for="f-form.cost">{{ __('messages.admin.cost') }}</label><input id="f-form.cost" type="number" wire:model="form.cost"
                    class="adm-input w-full"></div>
            @endcan
            <div><label class="adm-label" for="f-form.stock">{{ __('messages.admin.stock') }}</label><input id="f-form.stock" type="number" wire:model="form.stock" @cannot('products.update_stock') disabled @endcannot
                    class="adm-input w-full"></div>
            <div><label class="adm-label" for="f-form.low_stock_threshold">{{ __('messages.admin.low_stock_threshold') }}</label><input id="f-form.low_stock_threshold" type="number"
                    wire:model="form.low_stock_threshold"
                    class="adm-input w-full"></div>
            <div><label class="adm-label" for="f-form.manufacturer_warranty_months">{{ __('messages.admin.manuf_warranty') }}</label><input id="f-form.manufacturer_warranty_months" type="number"
                    wire:model="form.manufacturer_warranty_months"
                    class="adm-input w-full"></div>
            <div><label class="adm-label" for="f-form.agency_warranty_months">{{ __('messages.admin.agency_warranty') }}</label><input id="f-form.agency_warranty_months" type="number"
                    wire:model="form.agency_warranty_months"
                    class="adm-input w-full"></div>
            <div><label class="adm-label" for="f-form.sort_order">{{ __('messages.admin.sort_order') }}</label><input id="f-form.sort_order" type="number"
                    wire:model="form.sort_order"
                    class="adm-input w-full"></div>
        </div>

        @if ($form['type'] === 'tire')
            <div class="adm-card p-5 grid sm:grid-cols-4 gap-4">
                <h3 class="sm:col-span-4 font-bold text-ink">{{ __('messages.admin.tire_specifications') }}
                    <a href="{{ route('admin.tire-specs.index', 'width') }}" class="text-xs text-gold-ink hover:underline ms-3 font-normal" wire:navigate>{{ __('messages.admin.tire_specs.manage') }}</a></h3>
                @foreach ([['width', 'width'], ['aspect_ratio', 'aspect_ratio'], ['rim_diameter', 'rim_diameter'], ['load_index', 'load_index'], ['speed_rating', 'speed_rating']] as [$key, $type])
                    <div wire:key="spec-{{ $key }}">
                        <label class="adm-label">{{ __('messages.admin.tire_specs.fields.' . $type) }}</label>
                        <x-admin.select wire:model="form.tire.{{ $key }}" :options="$specChoices[$type]" :searchable="true" :nullable="! in_array($key, ['width', 'aspect_ratio', 'rim_diameter'])"
                            placeholder="{{ __('messages.admin.tire_specs.select') }}" />
                        @error("form.tire.$key") <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                @endforeach
                <div><label class="adm-label">{{ __('messages.admin.usage') }}</label>
                    <x-admin.select
                        wire:model="form.tire.usage_type"
                        :options="[['value' => 'summer', 'label' => __('messages.admin.summer')], ['value' => 'winter', 'label' => __('messages.admin.winter')], ['value' => 'all_season', 'label' => __('messages.admin.all_season')], ['value' => 'off_road', 'label' => __('messages.admin.off_road')]]"
                        :searchable="false"
                        :nullable="false"
                        placeholder="{{ __('messages.admin.select_usage') }}"
                    />
                </div>
                @foreach (['noise_db' => '1', 'weight_kg' => '0.1'] as $spec => $step)
                    <div><label class="adm-label" for="f-form.tire.{{ $spec }}">{{ __('messages.admin.marketing.' . $spec) }}</label>
                        <input id="f-form.tire.{{ $spec }}" type="number" step="{{ $step }}" wire:model="form.tire.{{ $spec }}" class="adm-input w-full">
                        @error("form.tire.$spec")<p class="adm-error">{{ $message }}</p>@enderror</div>
                @endforeach
                <label class="flex items-center gap-2 mt-6"><input type="checkbox" wire:model="form.tire.runflat"
                        class="adm-check"> {{ __('messages.admin.run_flat') }}</label>
            </div>
        @elseif ($form['type'] === 'battery')
            <div class="adm-card p-5 grid sm:grid-cols-3 gap-4">
                <h3 class="sm:col-span-3 font-bold text-ink">{{ __('messages.admin.battery_specifications') }}</h3>
                <div><label class="adm-label" for="f-form.battery.voltage">{{ __('messages.admin.voltage') }}</label><input id="f-form.battery.voltage" type="number"
                        wire:model="form.battery.voltage"
                        class="adm-input w-full"></div>
                <div><label class="adm-label" for="f-form.battery.ampere_hour">{{ __('messages.admin.ampere_hour') }}</label><input id="f-form.battery.ampere_hour" type="number"
                        wire:model="form.battery.ampere_hour"
                        class="adm-input w-full"></div>
                <div><label class="adm-label" for="f-form.battery.cca">{{ __('messages.admin.cca') }}</label><input id="f-form.battery.cca" type="number" wire:model="form.battery.cca"
                        class="adm-input w-full"></div>
                <div><label class="adm-label" for="f-form.battery.battery_type">{{ __('messages.admin.type') }}</label><input id="f-form.battery.battery_type" wire:model="form.battery.battery_type"
                        class="adm-input w-full"></div>
                <div><label class="adm-label" for="f-form.battery.terminal_position">{{ __('messages.admin.terminal_position') }}</label><input id="f-form.battery.terminal_position"
                        wire:model="form.battery.terminal_position"
                        class="adm-input w-full"></div>
                <div><label class="adm-label" for="f-form.battery.size_code">{{ __('messages.admin.size_code') }}</label><input dir="ltr" id="f-form.battery.size_code" wire:model="form.battery.size_code"
                        class="adm-input w-full"></div>
            </div>
        @endif

        <div class="adm-card p-5">
            <h3 class="font-bold text-ink mb-3">{{ __('messages.admin.images') }}</h3>
            <div class="flex flex-wrap gap-3 mb-3">
                @foreach ($images as $img)
                    <div class="relative w-28 text-center" wire:key="img-{{ $img->id }}">
                        <img src="{{ asset('storage/' . $img->path) }}" class="w-28 h-28 object-cover rounded-lg border {{ $img->is_primary ? 'border-gold' : 'border-line' }}">
                        <div class="flex justify-between mt-1 text-xs">
                            @if ($img->is_primary)<span class="text-gold-ink">{{ __('messages.admin.primary_image') }}</span>@else<button type="button" wire:click="makePrimary({{ $img->id }})" class="text-ink underline">{{ __('messages.admin.make_primary') }}</button>@endif
                            <button type="button" wire:click="removeImage({{ $img->id }})" wire:confirm="{{ __('messages.admin.delete_image_confirm') }}" class="text-danger">{{ __('messages.admin.delete') }}</button>
                        </div>
                    </div>
                @endforeach
                @foreach ($newImages as $i => $f)
                    <img src="{{ $f->temporaryUrl() }}" class="w-28 h-28 object-cover rounded-lg border border-dashed border-gold" wire:key="new-{{ $i }}">
                @endforeach
            </div>
            <input type="file" wire:model="newImages" multiple accept="image/png,image/jpeg,image/webp,image/avif" class="adm-file">
            <div wire:loading wire:target="newImages" class="text-xs text-muted">{{ __('messages.admin.uploading') }}</div>
            @error('newImages.*')<p class="adm-error">{{ $message }}</p>@enderror
            @unless ($productId)<p class="text-xs text-muted mt-1">{{ __('messages.admin.images_saved_with_product') }}</p>@endunless
        </div>

        <div class="adm-card p-5 grid sm:grid-cols-2 gap-4">
            <h3 class="sm:col-span-2 font-bold text-ink">{{ __('messages.admin.media.product_video') }}</h3>
            <x-admin.media-field :label="__('messages.admin.media.video')" model="videoFile" :file="$videoFile" :existing="$video" :video="true" :remove="$productId ? 'removeMedia(\'video\')' : null" />
            <x-admin.media-field :label="__('messages.admin.media.poster')" model="posterFile" :file="$posterFile" :existing="$videoPoster" :remove="$productId ? 'removeMedia(\'video_poster\')' : null" />
        </div>

        <div class="adm-card p-5">
            <h3 class="font-bold text-ink mb-3">{{ __('messages.admin.badges') }}</h3>
            <div class="flex flex-wrap gap-3">
                @foreach ($allBadges as $badge)
                    <label class="flex items-center gap-2 bg-subtle px-3 py-2 rounded-lg cursor-pointer">
                        <input type="checkbox" wire:model="badges" value="{{ $badge }}"
                            class="adm-check">
                        <span class="text-sm">{{ str_replace('_', ' ', $badge) }}</span>
                    </label>
                @endforeach
            </div>
        </div>

        <div class="adm-card p-5 flex flex-wrap items-center gap-4">
            <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_active"
                    class="adm-check"> {{ __('messages.admin.active') }}</label>
            <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_featured"
                    class="adm-check"> {{ __('messages.admin.featured') }}</label>
            <div class="ms-auto flex gap-2">
                <a href="{{ route('admin.products.index') }}"
                    class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</a>
                <button type="submit"
                    class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
            </div>
        </div>
    </form>
</div>
