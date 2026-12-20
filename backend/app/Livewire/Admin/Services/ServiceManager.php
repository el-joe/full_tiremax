<?php

namespace App\Livewire\Admin\Services;

use Livewire\Attributes\Url;
use App\Livewire\Concerns\WithCrudList;
use App\Models\Service;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Livewire\Attributes\Layout;
use Livewire\Attributes\On;
use Livewire\Component;
use Livewire\WithFileUploads;

class ServiceManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    use WithCrudList, WithFileUploads;

    #[Url(as: 'active', keep: false)]
    public string $activeFilter = '';

    protected array $filterKeys = ['activeFilter'];
    protected array $sortable = ['id', 'price', 'sort_order', 'created_at'];


    public bool $showForm = false;
    public array $form = [
        'slug' => '',
        'icon' => '',
        'duration_minutes' => 30,
        'price' => 0,
        'is_active' => true,
        'sort_order' => 0,
        'translations' => ['ar' => ['name' => '', 'description' => '', 'long_description' => '', 'faqs' => []], 'en' => ['name' => '', 'description' => '', 'long_description' => '', 'faqs' => []]],
    ];

    /** @var \Livewire\Features\SupportFileUploads\TemporaryUploadedFile|null */
    public $imageFile = null;
    public ?string $existingImage = null;
    public $videoFile = null;
    public $posterFile = null;
    public ?string $existingVideo = null;
    public ?string $existingPoster = null;

    protected function rules(): array
    {
        return [
            'form.translations.ar.name' => ['required', 'string'],
            'form.translations.en.name' => ['required', 'string'],
            'form.duration_minutes' => ['integer', 'min:5', 'max:480'],
            'form.price' => ['numeric', 'min:0'],
            'imageFile' => ['nullable', 'image', 'max:2048'],
            'videoFile' => ['nullable', 'file', 'mimetypes:video/mp4,video/webm', 'max:12288'],
            'posterFile' => ['nullable', 'mimes:jpg,jpeg,png,webp,avif', 'max:2048'],
            'form.translations.*.long_description' => ['nullable', 'string', 'max:20000'],
            'form.translations.*.faqs' => ['array', 'max:30'],
            'form.translations.*.faqs.*.question' => ['required', 'string', 'max:255'],
            'form.translations.*.faqs.*.answer' => ['required', 'string', 'max:2000'],
        ];
    }

    public function openCreate(): void
    {
        $this->authorizePermission('services.create');
        $this->reset('form', 'editingId', 'imageFile', 'existingImage', 'videoFile', 'posterFile', 'existingVideo', 'existingPoster');
        $this->form['translations'] = ['ar' => ['name' => '', 'description' => '', 'long_description' => '', 'faqs' => []], 'en' => ['name' => '', 'description' => '', 'long_description' => '', 'faqs' => []]];
        $this->form['is_active'] = true;
        $this->form['duration_minutes'] = 30;
        $this->showForm = true;
    }

    public function edit(int $id): void
    {
        $this->authorizePermission('services.update');
        $s = Service::with('translations')->findOrFail($id);
        $this->editingId = $id;
        $this->existingImage = $s->image;
        $this->imageFile = $this->videoFile = $this->posterFile = null;
        $this->existingVideo = $s->video;
        $this->existingPoster = $s->video_poster;
        $tr = fn (string $loc) => [
            'name' => $s->translate($loc)?->name ?? '',
            'description' => $s->translate($loc)?->description ?? '',
            'long_description' => $s->translate($loc)?->long_description ?? '',
            'faqs' => $s->translate($loc)?->faqs ?? [],
        ];
        $this->form = [
            'slug' => $s->slug,
            'icon' => $s->icon,
            'duration_minutes' => $s->duration_minutes,
            'price' => (float) $s->price,
            'is_active' => $s->is_active,
            'sort_order' => $s->sort_order,
            'translations' => ['ar' => $tr('ar'), 'en' => $tr('en')],
        ];
        $this->showForm = true;
    }

    public function save(): void
    {
        $this->authorizePermission($this->editingId ? 'services.update' : 'services.create');
        $this->validate();

        $s = $this->editingId ? Service::with('translations')->findOrFail($this->editingId) : new Service();

        $imagePath = $s->image ?? null;
        if ($this->imageFile) {
            $imagePath = \App\Support\ImageStore::put($this->imageFile, 'services', 1600);
        }

        foreach (['video' => 'videoFile', 'video_poster' => 'posterFile'] as $column => $upload) {
            if ($this->$upload) {
                Storage::disk('public')->delete((string) $s->$column);
                // the video passes through unchanged, the poster becomes AVIF
                $s->$column = \App\Support\ImageStore::put($this->$upload, 'services/video', 1280);
            }
        }

        $s->fill([
            'slug' => $this->form['slug'] ?: Str::slug($this->form['translations']['en']['name']),
            'icon' => $this->form['icon'],
            'image' => $imagePath,
            'duration_minutes' => (int) $this->form['duration_minutes'],
            'price' => (float) $this->form['price'],
            'is_active' => (bool) $this->form['is_active'],
            'sort_order' => (int) $this->form['sort_order'],
        ])->save();

        foreach ($this->form['translations'] as $locale => $tr) {
            $s->translateOrNew($locale)->fill(['faqs' => array_values($tr['faqs'] ?? [])] + $tr);
        }
        $s->save();

        $this->showForm = false;
        $this->editingId = null;
        $this->imageFile = $this->videoFile = $this->posterFile = null;
        $this->existingImage = null;
        $this->dispatch('toast', icon: 'success', title: __('messages.success'));
    }

    public function removeImage(): void
    {
        $this->authorizePermission('services.update');
        $this->existingImage = null;
        if ($this->editingId) {
            Service::findOrFail($this->editingId)->update(['image' => null]);
        }
    }

    public function addFaq(string $locale): void
    {
        abort_unless(in_array($locale, ['ar', 'en'], true), 404);
        $this->form['translations'][$locale]['faqs'][] = ['question' => '', 'answer' => ''];
    }

    public function removeFaq(string $locale, int $index): void
    {
        unset($this->form['translations'][$locale]['faqs'][$index]);
        $this->form['translations'][$locale]['faqs'] = array_values($this->form['translations'][$locale]['faqs'] ?? []);
    }

    /** @param string $column video | video_poster */
    public function removeMedia(string $column): void
    {
        $this->authorizePermission('services.update');
        abort_unless(in_array($column, ['video', 'video_poster'], true), 404);
        $s = Service::findOrFail($this->editingId);
        Storage::disk('public')->delete((string) $s->$column);
        $s->update([$column => null]);
        $this->{$column === 'video' ? 'existingVideo' : 'existingPoster'} = null;
    }

    public function confirmDelete(int $id): void
    {
        $this->authorizePermission('services.delete');
        $this->dispatch('confirm-delete', id: $id);
    }

    #[On('delete-confirmed')]
    public function delete(int $id): void
    {
        $this->authorizePermission('services.delete');
        Service::findOrFail($id)->delete();
        $this->dispatch('toast', icon: 'success', title: __('messages.deleted'));
    }

    #[Layout('components.admin.layout', ['title' => 'Services'])]
    public function render()
    {
        $this->authorizePermission('services.view');
        $items = Service::query()->with('translations')
            ->when($this->activeFilter !== '', fn ($q) => $q->where('is_active', $this->activeFilter === '1'))
            ->searchTranslated($this->search, ['name'], ['slug'])
            ->tap(fn ($q) => $this->applySort($q))
            ->paginate($this->pageSize());

        return view('livewire.admin.services.service-manager', compact('items'));
    }
}
