<div class="space-y-4">
    <div class="flex items-center justify-between gap-3 flex-wrap">
        <h2 class="text-xl font-bold">{{ __('messages.admin.most_viewed') }}</h2>
        <select wire:model.live="range" class="bg-stone-800 border border-stone-700 rounded-lg px-3 py-2 text-sm">
            <option value="7">7</option><option value="30">{{ __('messages.admin.last_30_days') }}</option><option value="90">90</option><option value="all">{{ __('messages.admin.all_time') }}</option>
        </select>
    </div>
    <div class="bg-stone-900 border border-stone-800 rounded-2xl overflow-hidden">
        <table class="w-full text-sm">
            <thead class="bg-stone-800/60 text-stone-300"><tr>
                <th class="px-4 py-3 text-start">#</th>
                <th class="px-4 py-3 text-start">{{ __('messages.admin.product') }}</th>
                <th class="px-4 py-3 text-start">{{ __('messages.admin.views') }}</th>
                <th class="px-4 py-3 text-start">{{ __('messages.admin.visitors') }}</th>
            </tr></thead>
            <tbody class="divide-y divide-stone-800">
                @forelse ($rows as $i => $r)
                    <tr class="hover:bg-stone-800/40">
                        <td class="px-4 py-3 text-stone-400">{{ $loop->iteration }}</td>
                        <td class="px-4 py-3 font-bold text-stone-100">{{ $r['product']->name }} <span class="text-stone-500 text-xs font-normal">{{ $r['product']->sku }}</span></td>
                        <td class="px-4 py-3 text-yellow-500 font-bold">{{ number_format($r['views']) }}</td>
                        <td class="px-4 py-3 text-stone-300">{{ number_format($r['visitors']) }}</td>
                    </tr>
                @empty
                    <tr><td colspan="4" class="px-4 py-8 text-center text-stone-500">{{ __('messages.admin.no_data') }}</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
