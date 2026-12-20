<?php

namespace App\Livewire\Admin\Settings;

use App\Models\Setting;
use Livewire\Attributes\Layout;
use Livewire\Attributes\Url;
use Livewire\Component;
use Livewire\WithFileUploads;

class SettingManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    use WithFileUploads;

    public array $form = [];

    /** Open settings tab (= setting group), kept in the URL so refresh/share stays on it. */
    #[Url(as: 'tab')]
    public string $tab = '';

    /** @var array<int, \Livewire\Features\SupportFileUploads\TemporaryUploadedFile|null> */
    public array $imageFiles = [];

    protected function rules(): array
    {
        return [
            'imageFiles.*' => ['nullable', 'image', 'max:2048'],
        ];
    }

    public function mount(): void
    {
        $this->authorizePermission('settings.view');
        $this->loadForm();
    }

    protected function loadForm(): void
    {
        $settings = Setting::with('translations')->orderBy('group')->orderBy('key')->get();

        foreach ($settings as $setting) {
            $this->form[$setting->id] = [
                // bool settings are stored as '0'/'1' strings; '0' would otherwise render as a checked box
                'value' => $setting->cast === 'bool' ? filter_var($setting->value, FILTER_VALIDATE_BOOLEAN) : $setting->value,
                'ar' => optional($setting->translate('ar'))->value ?? '',
                'en' => optional($setting->translate('en'))->value ?? '',
            ];
        }
    }

    /** One Save per settings section: persists every input of the group, then flushes caches once. */
    public function saveGroup(string $group): void
    {
        $this->authorizePermission('settings.update');
        $settings = Setting::with('translations')->where('group', $group)->get();

        // validate every upload of the section before writing anything
        $files = $settings->whereIn('cast', ['image', 'video'])->filter(fn ($st) => ! empty($this->imageFiles[$st->id]));
        if ($files->isNotEmpty()) {
            $this->validate($files->mapWithKeys(fn ($st) => ["imageFiles.{$st->id}" => $st->cast === 'video'
                ? ['nullable', 'file', 'mimetypes:video/mp4,video/webm', 'max:20480']
                : ['nullable', 'image', 'max:2048']])->all());
        }

        // audit C-02/H-08: a wrong email or a TikTok button pointing at Facebook shipped to production
        $hosts = ['facebook' => 'facebook.com', 'instagram' => 'instagram.com', 'tiktok' => 'tiktok.com', 'snapchat' => 'snapchat.com', 'youtube' => 'youtube.com'];
        foreach ($settings as $setting) {
            $value = trim((string) ($this->form[$setting->id]['value'] ?? ''));
            if ($value === '') {
                continue;
            }
            if ($setting->key === 'site_email' && !filter_var($value, FILTER_VALIDATE_EMAIL)) {
                $this->addError("form.{$setting->id}.value", __('validation.email', ['attribute' => $setting->key]));
            }
            if ($group === 'social' && isset($hosts[$setting->key])) {
                $host = strtolower((string) parse_url($value, PHP_URL_HOST));
                if (!str_ends_with($host, $hosts[$setting->key])) {
                    $this->addError("form.{$setting->id}.value", __('messages.admin.social_url_mismatch', ['site' => $hosts[$setting->key]]));
                }
            }
        }
        if ($this->getErrorBag()->isNotEmpty()) {
            return;
        }

        foreach ($settings as $setting) {
            $this->persist($setting);
        }

        if ($group === 'daftra' && \App\Integrations\Daftra::isEnabled() && ! \App\Integrations\Daftra::isActive()) {
            $this->dispatch('toast', icon: 'warning', title: __('messages.admin.daftra_not_configured'));
        }

        \App\Services\PublicSettings::flush();
        \App\Support\MailSettings::flush();
        $this->loadForm();

        $this->dispatch('toast', icon: 'success', title: __('messages.admin.save'));
    }

    private function persist(Setting $setting): void
    {
        $id = $setting->id;
        $data = $this->form[$id] ?? null;
        if ($data === null) {
            return;
        }

        if ($setting->is_translatable) {
            $setting->translateOrNew('ar')->fill(['value' => $data['ar']]);
            $setting->translateOrNew('en')->fill(['value' => $data['en']]);
            $setting->save();
        } elseif (in_array($setting->cast, ['image', 'video'], true)) {
            $value = $data['value'] ?? null;

            if (!empty($this->imageFiles[$id])) {
                // the favicon and the social share image stay as uploaded (browsers and WhatsApp/Facebook previews cannot read AVIF); videos pass through ImageStore unchanged
                $value = in_array($setting->key, \App\Console\Commands\ImagesToAvif::KEEP_SETTINGS, true)
                    ? $this->imageFiles[$id]->store('settings', 'public')
                    : \App\Support\ImageStore::put($this->imageFiles[$id], 'settings', $setting->key === 'logo' ? 600 : 1920);
            }

            $setting->update(['value' => $value]);
            unset($this->imageFiles[$id]);
        } else {
            $value = $setting->cast === 'bool' ? (($data['value'] ?? false) ? '1' : '0') : $data['value'];
            // `value` is a translated column: write every locale so reads don't depend on the admin's UI language
            foreach (['ar', 'en'] as $loc) {
                $setting->translateOrNew($loc)->value = $value;
            }
            $setting->save();
        }
    }

    public function removeImage(int $id): void
    {
        $this->authorizePermission('settings.update');
        $setting = Setting::findOrFail($id);
        $setting->update(['value' => null]);
        unset($this->imageFiles[$id]);
        $this->form[$id]['value'] = null;
    }

    #[Layout('components.admin.layout', ['title' => 'Settings'])]
    public function render()
    {
        $this->authorizePermission('settings.view');
        // sending limits and the follow-up switch are edited (and read) through WhatsappSettings on their own screens
        $groups = Setting::with('translations')
            ->where('key', 'not like', 'wa\_%')->where('key', 'not like', 'followups\_%')
            ->orderBy('group')
            ->orderBy('key')
            ->get()
            // the on/off switch of an integration comes before its credentials
            ->sortBy(fn ($s) => [$s->group, in_array($s->key, ['daftra_enabled', 'webhook_enabled'], true) ? 0 : 1, $s->key])
            ->groupBy('group');

        // hero fields follow the media type select
        $heroOrder = ['hero_media_type' => 0, 'hero_image' => 1, 'hero_poster' => 2, 'hero_video' => 3, 'hero_video_url' => 4];
        $groups = $groups->map(fn ($g) => $g->contains('key', 'hero_media_type')
            ? $g->sortBy(fn ($st) => isset($heroOrder[$st->key]) ? 'hero_' . $heroOrder[$st->key] : $st->key)->values() : $g);

        if (! $groups->has($this->tab)) {
            $this->tab = (string) $groups->keys()->first();
        }

        return view('livewire.admin.settings.setting-manager', compact('groups'));
    }
}
