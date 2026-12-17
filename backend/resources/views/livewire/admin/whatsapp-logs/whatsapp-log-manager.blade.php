<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.whatsapp_logs') }}</h2>
    </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$items->total()">
            <x-admin.select wire:model.live="statusFilter" :options="collect(['pending', 'queued', 'sent', 'delivered', 'read', 'failed'])->map(fn($s) => ['value' => $s, 'label' => __('messages.admin.' . $s)])->all()" :searchable="false" placeholder="{{ __('messages.admin.all_statuses') }}" class="w-40" />
            <x-admin.select wire:model.live="templateFilter" :options="$templates->map(fn($t) => ['value' => $t->id, 'label' => $t->key])->all()" placeholder="{{ __('messages.admin.all_templates') }}" class="w-48" />
            <x-admin.date-range />
        </x-admin.filter-bar>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.phone') }}</th>
                    <th>{{ __('messages.admin.customer') }}</th>
                    <th>{{ __('messages.admin.template') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th>{{ __('messages.admin.date') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $log)
                    <tr>
                        <td class="font-mono text-xs"><bdi dir="ltr">{{ $log->phone }}</bdi></td>
                        <td>{{ $log->customer?->name ?? '—' }}</td>
                        <td class="text-muted">{{ $log->template?->key ?? '—' }}</td>
                        <td>
                            <span class="adm-badge {{ $log->status === 'failed' ? 'adm-badge-red' : ($log->status === 'pending' ? 'adm-badge-gray' : 'adm-badge-green') }}">{{ $log->status }}</span>
                        </td>
                        <td class="text-muted text-xs"><bdi dir="ltr">{{ $log->created_at->format('Y-m-d H:i') }}</bdi></td>
                    </tr>
                @empty
                    <tr><td colspan="5"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $items->links() }}</div>
    </div>
</div>
