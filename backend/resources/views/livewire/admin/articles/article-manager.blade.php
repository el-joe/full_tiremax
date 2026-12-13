<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-xl font-bold">{{ __('messages.admin.articles') }}</h2>
        @can('articles.create')
            <button wire:click="openCreate" class="bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold px-4 py-2 rounded-lg text-sm">+ {{ __('messages.admin.add_new') }}</button>
        @endcan
    </div>
    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60 text-stone-300"><tr>
                <th class="px-4 py-3 text-start">#</th>
                <th class="px-4 py-3 text-start">{{ __('messages.admin.title') }}</th>
                <th class="px-4 py-3 text-start">{{ __('messages.admin.category') }}</th>
                <th class="px-4 py-3 text-start">{{ __('messages.admin.status') }}</th>
                <th class="px-4 py-3 text-end">{{ __('messages.admin.actions') }}</th>
            </tr></thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($items as $a)
                    <tr class="hover:bg-stone-800/40">
                        <td class="px-4 py-3 text-stone-400">{{ $a->id }}</td>
                        <td class="px-4 py-3 font-bold text-stone-100">{{ $a->title }}</td>
                        <td class="px-4 py-3 text-stone-400">{{ __('messages.admin.article_cat.'.$a->category) }}</td>
                        <td class="px-4 py-3"><span class="px-2 py-0.5 rounded-full text-xs {{ $a->is_published ? 'bg-emerald-500/20 text-emerald-400' : 'bg-stone-700 text-stone-300' }}">{{ $a->is_published ? __('messages.admin.published') : __('messages.admin.inactive') }}</span></td>
                        <td class="px-4 py-3 text-end">
                            @can('articles.update')<button wire:click="edit({{ $a->id }})" class="text-yellow-500 hover:underline text-xs me-3">{{ __('messages.admin.edit') }}</button>@endcan
                            @can('articles.delete')<button wire:click="confirmDelete({{ $a->id }})" class="text-red-400 hover:underline text-xs">{{ __('messages.admin.delete') }}</button>@endcan
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td></tr>
                @endforelse
            </tbody>
        </table>
        <div class="p-3">{{ $items->links() }}</div>
    </div>

    @if ($showForm)
        <div class="fixed inset-0 bg-black/60 flex items-center justify-center z-40 p-4" wire:click.self="$set('showForm', false)">
            <div class="bg-stone-900 border border-stone-800 rounded-2xl w-full max-w-3xl max-h-[90vh] overflow-y-auto p-6 space-y-4">
                <div class="flex justify-between items-center">
                    <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.add_new') }}</h3>
                    <button wire:click="$set('showForm', false)" class="text-stone-400 hover:text-stone-100">✕</button>
                </div>
                <div class="grid sm:grid-cols-2 gap-3">
                    @foreach (['ar' => 'arabic', 'en' => 'english'] as $l => $name)
                        <div>
                            <label class="text-xs text-stone-400">{{ __('messages.admin.title') }} ({{ __('messages.admin.'.$name) }})</label>
                            <input wire:model="form.translations.{{ $l }}.title" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                            @error('form.translations.'.$l.'.title') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                        </div>
                    @endforeach
                    @foreach (['ar' => 'arabic', 'en' => 'english'] as $l => $name)
                        <div>
                            <label class="text-xs text-stone-400">{{ __('messages.admin.excerpt') }} ({{ __('messages.admin.'.$name) }})</label>
                            <textarea rows="2" wire:model="form.translations.{{ $l }}.excerpt" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"></textarea>
                        </div>
                    @endforeach
                    @foreach (['ar' => 'arabic', 'en' => 'english'] as $l => $name)
                        <div class="sm:col-span-2">
                            <label class="text-xs text-stone-400">{{ __('messages.admin.body') }} ({{ __('messages.admin.'.$name) }})</label>
                            <textarea rows="6" wire:model="form.translations.{{ $l }}.body" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm"></textarea>
                        </div>
                    @endforeach
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.category') }}</label>
                        <select wire:model="form.category" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                            <option value="tires">{{ __('messages.admin.article_cat.tires') }}</option><option value="batteries">{{ __('messages.admin.article_cat.batteries') }}</option><option value="guide">{{ __('messages.admin.article_cat.guide') }}</option>
                        </select>
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.slug') }}</label>
                        <input wire:model="form.slug" dir="ltr" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        @error('form.slug') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.video_url') }}</label>
                        <input wire:model="form.video_url" dir="ltr" class="w-full bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
                        @error('form.video_url') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <div>
                        <label class="text-xs text-stone-400">{{ __('messages.admin.cover') }}</label>
                        <input type="file" wire:model="coverFile" accept="image/*" class="w-full text-sm">
                        @error('coverFile') <p class="text-red-400 text-xs mt-1">{{ $message }}</p> @enderror
                    </div>
                    <label class="flex items-center gap-2"><input type="checkbox" wire:model="form.is_published" class="rounded bg-stone-800 text-yellow-500"> {{ __('messages.admin.published') }}</label>
                </div>
                <div class="flex justify-end gap-2 pt-2 border-t border-stone-800">
                    <button wire:click="$set('showForm', false)" class="px-4 py-2 rounded-lg bg-stone-800 text-sm">{{ __('messages.admin.cancel') }}</button>
                    <button wire:click="save" class="px-4 py-2 rounded-lg bg-yellow-500 hover:bg-yellow-400 text-stone-950 font-bold text-sm">{{ __('messages.admin.save') }}</button>
                </div>
            </div>
        </div>
    @endif
</div>
