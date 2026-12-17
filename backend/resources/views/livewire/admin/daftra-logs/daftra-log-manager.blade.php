<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.daftra_logs') }}</h2>
            </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
                <x-admin.select wire:model.live="entityTypeFilter" :options="$entityTypes->map(fn($t) => ['value' => $t, 'label' => class_basename($t)])->all()" :searchable="false" placeholder="{{ __('messages.admin.all_types') }}" class="w-44" />
                <x-admin.select wire:model.live="statusFilter" :options="[['value' => 'success', 'label' => __('messages.admin.success_status')], ['value' => 'failed', 'label' => __('messages.admin.failed')], ['value' => 'pending', 'label' => __('messages.admin.pending')]]" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-40" />
                <x-admin.select wire:model.live="actionFilter" :options="$actions->map(fn($t) => ['value' => $t, 'label' => $t])->all()" :searchable="false" placeholder="{{ __('messages.admin.all_actions') }}" class="w-44" />
                <x-admin.date-range />
            </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.entity') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.daftra_id') }}</th>
                    <th>{{ __('messages.admin.error') }}</th>
                    <th>{{ __('messages.admin.synced_at') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $log)
                    <tr>
                        <td>
                            <span class="font-bold">{{ class_basename($log->syncable_type ?? 'Order') }}</span>
                            <span class="text-xs text-muted">#{{ $log->syncable_id ?? $log->order_id }}</span>
                        </td>
                        <td>
                            @php
                                $badge = match ($log->status) {
                                    'success' => 'bg-emerald-500/20 text-emerald-400',
                                    'failed' => 'bg-red-500/20 text-red-400',
                                    default => 'bg-stone-800 text-stone-300',
                                };
                            @endphp
                            <span class="adm-badge {{ $badge }}">{{ $log->status }}</span>
                        </td>
                        <td class="font-mono text-xs text-muted">
                            {{ $log->response['id'] ?? $log->response['Invoice']['id'] ?? '—' }}
                        </td>
                        <td class="text-xs text-danger max-w-xs truncate">
                            {{ $log->response['error'] ?? '—' }}
                        </td>
                        <td class="text-muted text-xs"><bdi dir="ltr">{{ $log->updated_at->format('Y-m-d H:i') }}</bdi></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="5"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
</div>
