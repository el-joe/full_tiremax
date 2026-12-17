<?php

namespace App\Livewire\Admin\WhatsappTemplates;

use App\Models\WhatsappLog;
use App\Models\WhatsappTemplate;
use App\Services\FollowUpService;
use App\Support\WhatsappSettings;
use Livewire\Attributes\Layout;
use Livewire\Attributes\On;
use Livewire\Attributes\Url;
use Livewire\Component;

/** WhatsApp automation: master switch, follow-up offers (timing, audience, text) and the event messages. */
class WhatsappTemplateManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    #[Url(as: 'tab', keep: false)]
    public string $tab = 'followups'; // followups | events

    public array $form = [];

    public bool $enabled = false;
    public string $since = '';

    public function mount(): void
    {
        $this->authorizePermission('whatsapp.view');
        $this->enabled = (bool) WhatsappSettings::get('followups_enabled');
        $this->since = (string) WhatsappSettings::get('followups_since');
        $this->loadForm();
    }

    protected function loadForm(): void
    {
        $templates = WhatsappTemplate::with('translations')->orderBy('key')->get();

        foreach ($templates as $template) {
            $this->form[$template->id] = [
                'is_active' => $template->is_active,
                'trigger_after_days' => $template->trigger_after_days,
                'order_type' => $template->order_type ?? '',
                'product_type' => $template->product_type ?? '',
                'subject_ar' => optional($template->translate('ar'))->subject ?? '',
                'subject_en' => optional($template->translate('en'))->subject ?? '',
                'body_ar' => optional($template->translate('ar'))->body ?? '',
                'body_en' => optional($template->translate('en'))->body ?? '',
            ];
        }
    }

    public function saveAutomation(): void
    {
        $this->authorizePermission('whatsapp.update');
        $this->validate(['since' => ['nullable', 'date_format:Y-m-d']]);
        // switching on without a date means "from today": past customers must not all get a message at once
        if ($this->enabled && $this->since === '') {
            $this->since = now()->toDateString();
        }
        WhatsappSettings::set('followups_enabled', $this->enabled ? 1 : 0);
        WhatsappSettings::set('followups_since', $this->since);

        $this->dispatch('toast', icon: 'success', title: __('messages.admin.saved'));
    }

    /** A new offer by purchase date (e.g. a seasonal one), saved inactive until its text is written. */
    public function addFollowUp(): void
    {
        $this->authorizePermission('whatsapp.create');
        $template = WhatsappTemplate::create([
            'key' => WhatsappTemplate::CUSTOM_PREFIX . now()->format('ymdHis'),
            'trigger_after_days' => 30,
            'is_active' => false,
            'variables' => ['customer_name', 'order_ref', 'product_name', 'product_type', 'purchase_date', 'booking_url', 'shop_url'],
        ]);
        $template->translateOrNew('ar')->fill(['subject' => __('messages.admin.automation.new_offer', [], 'ar'), 'body' => "مرحباً {{customer_name}}،\n\n"]);
        $template->translateOrNew('en')->fill(['subject' => __('messages.admin.automation.new_offer', [], 'en'), 'body' => "Hi {{customer_name}},\n\n"]);
        $template->save();
        $this->loadForm();
        $this->tab = 'followups';
        $this->dispatch('toast', icon: 'success', title: __('messages.created'));
    }

    public function confirmDelete(int $id): void
    {
        $this->authorizePermission('whatsapp.delete');
        $this->dispatch('confirm-delete', id: $id);
    }

    #[On('delete-confirmed')]
    public function delete(int $id): void
    {
        $this->authorizePermission('whatsapp.delete');
        // the built-in messages are used by the code, only admin-made offers can go
        WhatsappTemplate::where('key', 'like', WhatsappTemplate::CUSTOM_PREFIX . '%')->findOrFail($id)->delete();
        unset($this->form[$id]);
        $this->dispatch('toast', icon: 'success', title: __('messages.deleted'));
    }

    public function save(int $id): void
    {
        $this->authorizePermission('whatsapp.update');
        $template = WhatsappTemplate::with('translations')->findOrFail($id);
        $data = $this->form[$id];

        $this->validate([
            "form.{$id}.trigger_after_days" => ['nullable', 'integer', 'min:1', 'max:3650'],
            "form.{$id}.order_type" => ['nullable', 'in:basra,delivery'],
            "form.{$id}.product_type" => ['nullable', 'in:tire,battery'],
            "form.{$id}.body_ar" => ['required', 'string'],
            "form.{$id}.body_en" => ['required', 'string'],
        ]);

        $template->update([
            'is_active' => (bool) $data['is_active'],
            // only follow-up templates carry a delay; event-based ones stay null
            'trigger_after_days' => $template->trigger_after_days === null ? null : ($data['trigger_after_days'] ?: $template->trigger_after_days),
            'order_type' => ($data['order_type'] ?? '') ?: null,
            'product_type' => ($data['product_type'] ?? '') ?: null,
        ]);
        $template->translateOrNew('ar')->fill(['subject' => $data['subject_ar'], 'body' => $data['body_ar']]);
        $template->translateOrNew('en')->fill(['subject' => $data['subject_en'], 'body' => $data['body_en']]);
        $template->save();

        $this->dispatch('toast', icon: 'success', title: __('messages.admin.saved'));
    }

    #[Layout('components.admin.layout', ['title' => 'WhatsApp Templates'])]
    public function render(FollowUpService $followUps)
    {
        $this->authorizePermission('whatsapp.view');
        $all = WhatsappTemplate::with('translations')->orderBy('trigger_after_days')->orderBy('key')->get();
        [$delayed, $events] = $all->partition(fn ($t) => $t->trigger_after_days !== null);

        // last 30 days per template: sent / failed / waiting
        $stats = WhatsappLog::where('created_at', '>=', now()->subDays(30))
            ->selectRaw("whatsapp_template_id, SUM(status = 'sent') sent, SUM(status = 'failed') failed, SUM(status IN ('queued','pending')) waiting")
            ->groupBy('whatsapp_template_id')->get()->keyBy('whatsapp_template_id');
        $upcoming = $delayed->where('key', '!=', WhatsappTemplate::CART_ABANDONMENT)
            ->mapWithKeys(fn ($t) => [$t->id => $followUps->dueOrders($t, now(), now()->addDays(7))->count()]);

        return view('livewire.admin.whatsapp-templates.whatsapp-template-manager', [
            'templates' => $this->tab === 'events' ? $events : $delayed,
            'stats' => $stats,
            'upcoming' => $upcoming,
        ]);
    }
}
