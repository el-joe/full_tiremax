<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.reviews') }}</h2>
        @can('reviews.create')
            <button wire:click="openCreate" class="adm-btn adm-btn-primary">+ {{ __('messages.admin.experiences.add') }}</button>
        @endcan
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$reviews->total()">
                <x-admin.select wire:model.live="status" :options="[['value' => 'pending', 'label' => __('messages.admin.pending')], ['value' => 'approved', 'label' => __('messages.admin.approved')], ['value' => 'rejected', 'label' => __('messages.admin.rejected')], ['value' => 'all', 'label' => __('messages.admin.all')]]" :searchable="false" placeholder="{{ __('messages.admin.status') }}" class="w-36" />
                <x-admin.select wire:model.live="rating" :options="[['value' => '1', 'label' => '1'], ['value' => '2', 'label' => '2'], ['value' => '3', 'label' => '3'], ['value' => '4', 'label' => '4'], ['value' => '5', 'label' => '5']]" :searchable="false" placeholder="{{ __('messages.admin.rating') }}" class="w-28" />
                <x-admin.select wire:model.live="typeFilter" :options="[['value' => 'customer', 'label' => __('messages.admin.customer')], ['value' => 'expert', 'label' => __('messages.admin.expert')]]" :searchable="false" placeholder="{{ __('messages.admin.type') }}" class="w-32" />
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.customer') }}</th>
                    <th>{{ __('messages.admin.product') }}</th>
                    <th>{{ __('messages.admin.rating') }}</th>
                    <th>{{ __('messages.admin.comment') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.date') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($reviews as $r)
                    <tr>
                        <td class="text-ink">{{ $r->author_name ?: ($r->customer?->name ?? '—') }}
                            @if ($r->kind !== 'text')<span class="adm-badge adm-badge-amber ms-1">{{ __('messages.admin.experiences.kinds.' . $r->kind) }}</span>@endif</td>
                        <td class="text-muted">{{ $r->product?->name ?? '—' }}</td>
                        <td>
                            <span class="text-gold-ink tracking-tight">
                                {{ str_repeat('★', $r->rating) }}{{ str_repeat('☆', 5 - $r->rating) }}
                            </span>
                        </td>
                        <td class="text-muted max-w-xs truncate" title="{{ $r->comment }}">
                            {{ \Illuminate\Support\Str::limit($r->comment, 60) }}
                        </td>
                        <td>
                            @if (is_null($r->is_approved))
                                <span class="adm-badge adm-badge-amber">{{ __('messages.admin.pending') }}</span>
                            @elseif ($r->is_approved)
                                <span class="adm-badge adm-badge-green">{{ __('messages.admin.approved') }}</span>
                            @else
                                <span class="adm-badge adm-badge-red">{{ __('messages.admin.rejected') }}</span>
                            @endif
                        </td>
                        <td class="text-muted"><bdi dir="ltr">{{ $r->created_at->format('Y-m-d') }}</bdi></td>
                        <td class="text-end whitespace-nowrap"><div class="adm-actions">
                            @if ($r->is_approved !== true)
                                @can('reviews.moderate')
<button wire:click="approve({{ $r->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.approve') }}</button>
@endcan
                            @endif
                            @if ($r->is_approved !== false)
                                @can('reviews.moderate')
<button wire:click="reject({{ $r->id }})" class="adm-btn adm-btn-ghost adm-btn-sm">{{ __('messages.admin.reject') }}</button>
@endcan
                            @endif
                            @can('reviews.update')
<button wire:click="edit({{ $r->id }})" class="adm-icon-btn" title="{{ __('messages.admin.edit') }}" aria-label="{{ __('messages.admin.edit') }}"><x-admin.icon name="edit" /></button>
@endcan
                            @can('reviews.delete')
<button wire:click="confirmDelete({{ $r->id }})" class="adm-icon-btn is-danger" title="{{ __('messages.admin.delete') }}" aria-label="{{ __('messages.admin.delete') }}"><x-admin.icon name="trash" /></button>
@endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="7"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $reviews->links() }}</div>
    </div>
    @if ($showForm)
        <div class="adm-overlay" wire:click.self="$set('showForm', false)">
            <div class="adm-modal max-w-2xl space-y-4">
                <h3 class="text-lg font-bold">{{ $editingId ? __('messages.admin.edit') : __('messages.admin.experiences.add') }}</h3>
                <div class="grid sm:grid-cols-2 gap-3">
                    <div class="sm:col-span-2"><label class="adm-label">{{ __('messages.admin.product') }}</label>
                        <x-admin.select wire:model="form.product_id" :options="$products" placeholder="—" />
                        @error('form.product_id')<p class="adm-error">{{ $message }}</p>@enderror</div>
                    <div><label class="adm-label" for="f-form.author_name">{{ __('messages.admin.experiences.author_name') }}</label>
                        <input id="f-form.author_name" wire:model="form.author_name" class="adm-input w-full">
                        <p class="text-xs text-muted mt-1">{{ __('messages.admin.experiences.author_hint') }}</p></div>
                    <div><label class="adm-label">{{ __('messages.admin.rating') }}</label>
                        <x-admin.select wire:model="form.rating" :options="collect(range(5, 1))->map(fn ($n) => ['value' => $n, 'label' => (string) $n])->all()" :searchable="false" :nullable="false" /></div>
                    <div><label class="adm-label">{{ __('messages.admin.type') }}</label>
                        <x-admin.select wire:model.live="form.kind" :options="collect(\App\Models\Review::KINDS)->map(fn ($k) => ['value' => $k, 'label' => __('messages.admin.experiences.kinds.' . $k)])->all()" :searchable="false" :nullable="false" /></div>
                    <label class="flex items-center gap-2 mt-6"><input type="checkbox" wire:model="form.is_approved" class="adm-check"> {{ __('messages.admin.approved') }}</label>
                    <div class="sm:col-span-2"><label class="adm-label" for="f-form.comment">{{ __('messages.admin.comment') }}</label>
                        <textarea id="f-form.comment" wire:model="form.comment" class="adm-input w-full" rows="3"></textarea>
                        @error('form.comment')<p class="adm-error">{{ $message }}</p>@enderror</div>
                    @if ($form['kind'] !== 'text')
                        <x-admin.media-field :label="__('messages.admin.experiences.media')" model="mediaFile" :file="$mediaFile" :existing="$existingMedia" :video="$form['kind'] === 'video'" :remove="$editingId ? 'removeMedia(\'media\')' : null" />
                        @if ($form['kind'] === 'video')
                            <x-admin.media-field :label="__('messages.admin.media.poster')" model="posterFile" :file="$posterFile" :existing="$existingPoster" :remove="$editingId ? 'removeMedia(\'poster\')' : null" />
                        @endif
                    @endif
                </div>
                <div class="adm-modal-foot">
                    <button wire:click="$set('showForm', false)" class="adm-btn adm-btn-ghost">{{ __('messages.admin.cancel') }}</button>
                    @canany(['reviews.create', 'reviews.update'])
<button wire:click="save" class="adm-btn adm-btn-primary">{{ __('messages.admin.save') }}</button>
@endcanany
                </div>
            </div>
        </div>
    @endif
</div>
