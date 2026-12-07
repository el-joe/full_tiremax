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
        $imageIds = $settings->where('cast', 'image')->pluck('id')->filter(fn ($id) => ! empty($this->imageFiles[$id]));
        if ($imageIds->isNotEmpty()) {
            $this->validate($imageIds->mapWithKeys(fn ($id) => ["imageFiles.$id" => ['nullable', 'image', 'max:2048']])->all());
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
        } elseif ($setting->cast === 'image') {
            $value = $data['value'] ?? null;

            if (!empty($this->imageFiles[$id])) {
                $value = $this->imageFiles[$id]->store('settings', 'public');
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
        $groups = Setting::with('translations')
            ->orderBy('group')
            ->orderBy('key')
            ->get()
            ->groupBy('group');

        if (! $groups->has($this->tab)) {
            $this->tab = (string) $groups->keys()->first();
        }

        return view('livewire.admin.settings.setting-manager', compact('groups'));
    }
}
