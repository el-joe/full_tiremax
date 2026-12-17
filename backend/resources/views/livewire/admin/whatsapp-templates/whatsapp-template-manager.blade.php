<div class="space-y-5">
    <x-admin.page-header :title="__('messages.admin.automation.title')" :subtitle="__('messages.admin.automation.subtitle')">
        @can('whatsapp.create')
            <button type="button" wire:click="addFollowUp" class="adm-btn adm-btn-primary"><x-admin.icon name="plus" /> {{ __('messages.admin.automation.add') }}</button>
        @endcan
    </x-admin.page-header>

    <form wire:submit="saveAutomation" class="adm-card p-5 flex flex-wrap items-end gap-x-6 gap-y-4">
        <label class="flex items-start gap-3 flex-1 min-w-64 cursor-pointer">
            <input type="checkbox" role="switch" wire:model="enabled" class="adm-switch mt-1">
            <span><span class="font-bold block">{{ __('messages.admin.automation.enable') }}</span>
                <span class="text-sm text-muted">{{ __('messages.admin.automation.enable_hint') }}</span></span>
        </label>
        <div>
            <label class="adm-label" for="fu-since">{{ __('messages.admin.automation.since') }}</label>
            <input id="fu-since" type="date" dir="ltr" wire:model="since" class="adm-input">
            @error('since') <p class="adm-error">{{ $message }}</p> @enderror
        </div>
        @can('whatsapp.update')
            <button class="adm-btn adm-btn-dark">{{ __('messages.admin.save') }}</button>
        @endcan
    </form>

    <div class="adm-tabs" role="tablist">
        @foreach (['followups', 'events'] as $k)
            <button type="button" role="tab" aria-selected="{{ $tab === $k ? 'true' : 'false' }}" wire:click="$set('tab', '{{ $k }}')" class="adm-tab">{{ __("messages.admin.automation.tab_$k") }}</button>
        @endforeach
    </div>

    @forelse ($templates as $template)
        @php
            $id = $template->id;
            $known = \Illuminate\Support\Facades\Lang::has('messages.admin.whatsapp_templates.' . $template->key);
            $custom = str_starts_with($template->key, \App\Models\WhatsappTemplate::CUSTOM_PREFIX);
            $s = $stats->get($id);
        @endphp
        <details class="adm-card group" wire:key="tpl-{{ $id }}" wire:ignore.self>
            <summary class="p-4 sm:p-5 flex items-center gap-4 cursor-pointer list-none">
                <span class="adm-icon-tile"><x-admin.icon :name="$template->trigger_after_days ? 'clock' : 'message'" /></span>
                <span class="flex-1 min-w-0">
                    <span class="font-bold block truncate">{{ $known ? __('messages.admin.whatsapp_templates.' . $template->key . '.name') : ($template->subject ?: $template->key) }}</span>
                    <span class="text-sm text-muted block truncate">
                        @if ($template->trigger_after_days) {{ __('messages.admin.automation.after_days', ['days' => $template->trigger_after_days]) }} ·
                            {{ $template->product_type ? __('messages.admin.' . $template->product_type) : __('messages.admin.automation.all_products') }} ·
                            {{ $template->order_type ? __('messages.admin.' . $template->order_type) : __('messages.admin.automation.all_orders') }}
                        @elseif ($known) {{ __('messages.admin.whatsapp_templates.' . $template->key . '.desc') }} @endif
                    </span>
                </span>
                <span class="hidden md:flex items-center gap-4 text-sm text-muted tabular-nums">
                    @if ($upcoming->get($id)) <span>{{ __('messages.admin.automation.due_week', ['n' => $upcoming->get($id)]) }}</span> @endif
                    <span>{{ __('messages.admin.automation.sent_30', ['n' => (int) ($s->sent ?? 0)]) }}</span>
                    @if ((int) ($s->failed ?? 0)) <span class="text-danger">{{ __('messages.admin.automation.failed_30', ['n' => $s->failed]) }}</span> @endif
                </span>
                <span class="adm-badge {{ $template->is_active ? 'adm-badge-green' : 'adm-badge-gray' }}">{{ $template->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}</span>
                <x-admin.icon name="chevron" class="transition-transform group-open:rotate-180 text-muted" />
            </summary>
            <div class="border-t border-line p-4 sm:p-5 space-y-4">
                <div class="flex flex-wrap items-end gap-4">
                    <label class="flex items-center gap-2 font-bold cursor-pointer"><input type="checkbox" role="switch" wire:model="form.{{ $id }}.is_active" class="adm-switch"> {{ __('messages.admin.active') }}</label>
                    @if ($template->trigger_after_days !== null)
                        <div class="w-40"><label class="adm-label" for="f-form.{{ $id }}.trigger_after_days">{{ __('messages.admin.trigger_after_days') }}</label>
                            <input id="f-form.{{ $id }}.trigger_after_days" type="number" min="1" wire:model="form.{{ $id }}.trigger_after_days" class="adm-input w-full">
                            @error("form.{$id}.trigger_after_days") <p class="adm-error">{{ $message }}</p> @enderror</div>
                        @if ($template->key !== \App\Models\WhatsappTemplate::CART_ABANDONMENT)
                            <div class="w-48"><label class="adm-label" for="f-form.{{ $id }}.product_type">{{ __('messages.admin.automation.product_type') }}</label>
                                <select id="f-form.{{ $id }}.product_type" wire:model="form.{{ $id }}.product_type" class="adm-input w-full">
                                    <option value="">{{ __('messages.admin.automation.all_products') }}</option>
                                    <option value="tire">{{ __('messages.admin.tire') }}</option><option value="battery">{{ __('messages.admin.battery') }}</option>
                                </select></div>
                            <div class="w-48"><label class="adm-label" for="f-form.{{ $id }}.order_type">{{ __('messages.admin.automation.order_type') }}</label>
                                <select id="f-form.{{ $id }}.order_type" wire:model="form.{{ $id }}.order_type" class="adm-input w-full">
                                    <option value="">{{ __('messages.admin.automation.all_orders') }}</option>
                                    <option value="basra">{{ __('messages.admin.basra') }}</option><option value="delivery">{{ __('messages.admin.delivery') }}</option>
                                </select></div>
                        @endif
                    @endif
                </div>
                @if (!empty($template->variables))
                    <div class="flex flex-wrap items-center gap-1.5 text-xs">
                        <span class="text-muted">{{ __('messages.admin.available_variables') }}:</span>
                        @foreach ($template->variables as $var)
                            <code class="adm-code" dir="ltr">&#123;&#123;{{ $var }}&#125;&#125;</code>
                        @endforeach
                    </div>
                @endif
                <div class="grid lg:grid-cols-2 gap-4">
                    @foreach (['ar' => 'rtl', 'en' => 'ltr'] as $loc => $dir)
                        <div class="space-y-3">
                            <div><label class="adm-label" for="f-form.{{ $id }}.subject_{{ $loc }}">{{ __("messages.admin.subject_$loc") }}</label>
                                <input id="f-form.{{ $id }}.subject_{{ $loc }}" type="text" dir="{{ $dir }}" wire:model="form.{{ $id }}.subject_{{ $loc }}" class="adm-input w-full"></div>
                            <div><label class="adm-label" for="f-form.{{ $id }}.body_{{ $loc }}">{{ __("messages.admin.body_$loc") }}</label>
                                <textarea id="f-form.{{ $id }}.body_{{ $loc }}" dir="{{ $dir }}" rows="7" wire:model="form.{{ $id }}.body_{{ $loc }}" class="adm-input w-full"></textarea>
                                @error("form.{$id}.body_$loc") <p class="adm-error">{{ $message }}</p> @enderror</div>
                        </div>
                    @endforeach
                </div>
                <div class="flex justify-end gap-2">
                    @if ($custom) @can('whatsapp.delete')
                        <button type="button" wire:click="confirmDelete({{ $id }})" class="adm-btn adm-btn-danger">{{ __('messages.admin.delete') }}</button>
                    @endcan @endif
                    @can('whatsapp.update')
                        <button type="button" wire:click="save({{ $id }})" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                    @endcan
                </div>
            </div>
        </details>
    @empty
        <x-admin.empty />
    @endforelse
</div>
