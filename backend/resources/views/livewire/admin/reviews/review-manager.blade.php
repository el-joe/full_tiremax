<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.reviews') }}</h2>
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
                        <td class="text-ink">{{ $r->customer?->name ?? '—' }}</td>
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
</div>
