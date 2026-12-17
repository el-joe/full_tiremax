<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.articles') }}</h2>
        @can('articles.create')
            <button wire:click="openCreate" class="adm-btn adm-btn-primary"><x-admin.icon name="plus" :size="17" /> {{ __('messages.admin.add_new') }}</button>
        @endcan
    </div>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead><tr>
                <th>#</th>
                <th>{{ __('messages.admin.title') }}</th>
                <th>{{ __('messages.admin.category') }}</th>
                <th>{{ __('messages.admin.status') }}</th>
                <th class="text-end">{{ __('messages.admin.actions') }}</th>
            </tr></thead>
            <tbody>
                @forelse ($items as $a)
                    <tr>
                        <td class="text-muted">{{ $a->id }}</td>
                        <td class="font-bold text-ink">{{ $a->title }}</td>
                        <td class="text-muted">{{ __('messages.admin.article_cat.'.$a->category) }}</td>
                        <td><span class="adm-badge {{ $a->is_published ? 'adm-badge-green' : 'adm-badge-gray' }}">{{ $a->is_published ? __('messages.admin.published') : __('messages.admin.inactive') }}</span></td>
                        <td class="text-end"><div class="adm-actions">
                            @can('articles.update')<button wire:click="edit({{ $a->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>@endcan
                            @can('articles.delete')<button wire:click="confirmDelete({{ $a->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr><td colspan="5"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    @if ($showForm)
        <div class="adm-overlay" wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-3xl space-y-4">
                <div class="adm-modal-head">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}</h3>
                    <button type="button" wire:click="$set('showForm', false)" class="adm-icon-btn" aria-label="{{ __('messages.admin.close') }}"><x-admin.icon name="x" :size="20" /></button>
                </div>
                <div class="grid sm:grid-cols-2 gap-3">
                    @foreach (['ar' => 'arabic', 'en' => 'english'] as $l => $name)
                        <div>
                            <label class="adm-label" for="f-form.translations.{{ $l }}.title">{{ __('messages.admin.title') }} ({{ __('messages.admin.'.$name) }})</label>
                            <input id="f-form.translations.{{ $l }}.title" wire:model="form.translations.{{ $l }}.title" class="adm-input w-full">
                            @error('form.translations.'.$l.'.title') <p class="adm-error">{{ $message }}</p> @enderror
                        </div>
                    @endforeach
                    @foreach (['ar' => 'arabic', 'en' => 'english'] as $l => $name)
                        <div>
                            <label class="adm-label" for="f-form.translations.{{ $l }}.excerpt">{{ __('messages.admin.excerpt') }} ({{ __('messages.admin.'.$name) }})</label>
                            <textarea id="f-form.translations.{{ $l }}.excerpt" rows="2" wire:model="form.translations.{{ $l }}.excerpt" class="adm-input w-full"></textarea>
                        </div>
                    @endforeach
                    @foreach (['ar' => 'arabic', 'en' => 'english'] as $l => $name)
                        <div class="sm:col-span-2">
                            <label class="adm-label" for="f-form.translations.{{ $l }}.body">{{ __('messages.admin.body') }} ({{ __('messages.admin.'.$name) }})</label>
                            <textarea id="f-form.translations.{{ $l }}.body" rows="6" wire:model="form.translations.{{ $l }}.body" class="adm-input w-full"></textarea>
                        </div>
                    @endforeach
                    <div>
                        <label class="adm-label" for="f-form.category">{{ __('messages.admin.category') }}</label>
                        <select id="f-form.category" wire:model="form.category" class="adm-input w-full">
                            <option value="tires">{{ __('messages.admin.article_cat.tires') }}</option><option value="batteries">{{ __('messages.admin.article_cat.batteries') }}</option><option value="guide">{{ __('messages.admin.article_cat.guide') }}</option>
                        </select>
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.slug">{{ __('messages.admin.slug') }}</label>
                        <input id="f-form.slug" wire:model="form.slug" dir="ltr" class="adm-input w-full">
                        @error('form.slug') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-form.video_url">{{ __('messages.admin.video_url') }}</label>
                        <input id="f-form.video_url" wire:model="form.video_url" dir="ltr" class="adm-input w-full">
                        @error('form.video_url') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="adm-label" for="f-coverFile">{{ __('messages.admin.cover') }}</label>
                        <input id="f-coverFile" type="file" wire:model="coverFile" accept="image/*" class="adm-file">
                        @error('coverFile') <p class="adm-error">{{ $message }}</p> @enderror
                    </div>
                    <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_published" class="adm-check"> {{ __('messages.admin.published') }}</label>
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)" class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    <button wire:click="save" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
