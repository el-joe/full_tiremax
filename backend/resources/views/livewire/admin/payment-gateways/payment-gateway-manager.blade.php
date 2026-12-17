<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-2xl font-bold">{{ __('messages.admin.payment_gateways') }}</h2>
    </div>
    <div class="adm-card overflow-hidden">
        <div class="adm-table-wrap"><table class="adm-table">
            <thead>
                <tr>
                    <th>{{ __('messages.admin.driver') }}</th>
                    <th>{{ __('messages.admin.name') }}</th>
                    <th>{{ __('messages.admin.status') }}</th>
                    <th class="text-end">{{ __('messages.admin.actions') }}</th>
                </tr>
            </thead>
            <tbody>
                @forelse ($items as $gateway)
                    <tr wire:key="gateway-{{ $gateway->id }}">
                        <td class="font-mono text-xs text-muted">{{ $gateway->name }}</td>
                        <td>
                            <input type="text" wire:key="name-{{ $gateway->id }}" @cannot('payment_gateways.update') disabled @endcannot
                                x-data="{ value: @js($gateway->display_name) }" x-model="value"
                                x-on:keydown.enter="$wire.updateDisplayName({{ $gateway->id }}, value)"
                                class="adm-input w-full">
                        </td>
                        <td>
                            @can('payment_gateways.update')
<button wire:click="toggleActive({{ $gateway->id }})"
                                class="adm-badge {{ $gateway->is_active ? 'adm-badge-green' : 'adm-badge-gray' }}">
                                {{ $gateway->is_active ? __('messages.admin.active') : __('messages.admin.inactive') }}
                            </button>
@endcan
                        </td>
                        <td class="text-end"><div class="adm-actions">
                            @can('payment_gateways.update')
                            <button
                                x-data
                                x-on:click="$wire.updateDisplayName({{ $gateway->id }}, $el.closest('tr').querySelector('input').value)"
                                class="adm-btn adm-btn-primary adm-btn-sm">
                                {{ __('messages.admin.save') }}
                            </button>
                            @endcan
                        </div></td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="4"><x-admin.empty /></td>
                    </tr>
                @endforelse
            </tbody>
        </table></div>
    </div>
</div>
