<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.audit_logs') }}</h2>
            </div>
    <x-admin.filter-bar :active="$this->hasActiveFilters()" :total="$logs->total()">
                <select wire:model.live="adminFilter" class="adm-input">
                    <option value="">{{ __('messages.admin.all_admins') }}</option>
                    @foreach ($admins as $a)<option value="{{ $a->id }}">{{ $a->name }}</option>@endforeach
                </select>
                <select wire:model.live="actionFilter" class="adm-input">
                    <option value="">{{ __('messages.admin.all_actions') }}</option>
                    @foreach ($actions as $a)<option value="{{ $a }}">{{ $a }}</option>@endforeach
                </select>
                <select wire:model.live="subjectFilter" class="adm-input">
                    <option value="">{{ __('messages.admin.all_subjects') }}</option>
                    @foreach ($subjects as $s)<option value="{{ $s }}">{{ class_basename($s) }}</option>@endforeach
                </select>
                <x-admin.date-range />
            </x-admin.filter-bar>

    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.date') }}</th>
                    <th>{{ __('messages.admin.admin') }}</th>
                    <th>{{ __('messages.admin.action') }}</th>
                    <th>{{ __('messages.admin.subject') }}</th>
                    <th>{{ __('messages.admin.ip') }}</th>
                    <th>{{ __('messages.admin.details') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($logs as $l)
                    <tr class="align-top" wire:key="log-{{ $l->id }}">
                        <td class="text-muted text-xs whitespace-nowrap"><bdi dir="ltr">{{ $l->created_at?->format('Y-m-d H:i') }}</bdi></td>
                        <td>{{ $l->admin?->name ?? '—' }}</td>
                        <td class="font-mono text-xs text-gold-ink">{{ $l->action }}</td>
                        <td class="text-muted text-xs">{{ $l->subject_type ? class_basename($l->subject_type).' #'.$l->subject_id : '—' }}</td>
                        <td class="text-muted text-xs">{{ $l->ip }}</td>
                        <td class="text-muted text-xs font-mono break-all">{{ $l->changes ? \Illuminate\Support\Str::limit(json_encode($l->changes, JSON_UNESCAPED_UNICODE), 160) : '' }}</td>
                    </tr>
                @empty
                    <tr><td colspan="6"><x-admin.empty /></td></tr>
                @endforelse
            </tbody>
        </table></div>
        <div class="p-3">{{ $logs->links() }}</div>
    </div>
</div>
