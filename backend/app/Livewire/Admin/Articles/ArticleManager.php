<?php

namespace App\Livewire\Admin\Articles;

use App\Livewire\Concerns\WithCrudList;
use App\Models\Article;
use Illuminate\Support\Str;
use Livewire\Attributes\Layout;
use Livewire\Attributes\On;
use Livewire\Component;
use Livewire\WithFileUploads;

class ArticleManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;
    use WithCrudList;
    use WithFileUploads;

    protected array $sortable = ['id', 'published_at', 'created_at'];

    public bool $showForm = false;
    public $coverFile = null;
    public array $form = [
        'slug' => '', 'cover' => null, 'video_url' => '', 'category' => 'tires', 'is_published' => true,
        'translations' => ['ar' => ['title' => '', 'excerpt' => '', 'body' => ''], 'en' => ['title' => '', 'excerpt' => '', 'body' => '']],
    ];

    protected function rules(): array
    {
        return [
            'form.translations.ar.title' => ['required', 'string', 'max:200'],
            'form.translations.en.title' => ['required', 'string', 'max:200'],
            'form.translations.*.excerpt' => ['nullable', 'string', 'max:500'],
            'form.translations.*.body' => ['nullable', 'string', 'max:60000'],
            'form.slug' => ['nullable', 'string', 'max:150', 'regex:/^[a-z0-9\-]+$/'],
            'form.category' => ['required', 'in:tires,batteries,guide'],
            'form.video_url' => ['nullable', 'url', 'max:255'],
            'coverFile' => ['nullable', 'image', 'max:3072'],
        ];
    }

    public function openCreate(): void
    {
        $this->authorizePermission('articles.create');
        $this->reset('form', 'editingId', 'coverFile');
        $this->form['translations'] = ['ar' => ['title' => '', 'excerpt' => '', 'body' => ''], 'en' => ['title' => '', 'excerpt' => '', 'body' => '']];
        $this->form['category'] = 'tires';
        $this->form['is_published'] = true;
        $this->showForm = true;
    }

    public function edit(int $id): void
    {
        $this->authorizePermission('articles.update');
        $a = Article::findOrFail($id);
        $this->editingId = $id;
        $this->coverFile = null;
        $this->form = [
            'slug' => $a->slug, 'cover' => $a->cover, 'video_url' => (string) $a->video_url, 'category' => $a->category, 'is_published' => $a->is_published,
            'translations' => [
                'ar' => ['title' => $a->translate('ar')->title ?? '', 'excerpt' => $a->translate('ar')->excerpt ?? '', 'body' => $a->translate('ar')->body ?? ''],
                'en' => ['title' => $a->translate('en')->title ?? '', 'excerpt' => $a->translate('en')->excerpt ?? '', 'body' => $a->translate('en')->body ?? ''],
            ],
        ];
        $this->showForm = true;
    }

    public function save(): void
    {
        $this->authorizePermission($this->editingId ? 'articles.update' : 'articles.create');
        $this->validate();
        $a = $this->editingId ? Article::findOrFail($this->editingId) : new Article();
        $slug = $this->form['slug'] ?: Str::slug($this->form['translations']['en']['title']) ?: 'article-' . Str::lower(Str::random(6));
        if (Article::withTrashed()->where('slug', $slug)->where('id', '!=', $a->id ?? 0)->exists()) {
            $slug .= '-' . Str::lower(Str::random(4));
        }
        $a->fill([
            'slug' => $slug,
            'cover' => $this->coverFile ? \App\Support\ImageStore::put($this->coverFile, 'articles', 1920) : $this->form['cover'],
            'video_url' => $this->form['video_url'] ?: null,
            'category' => $this->form['category'],
            'is_published' => (bool) $this->form['is_published'],
            'published_at' => $a->published_at ?? now(),
        ])->save();
        foreach ($this->form['translations'] as $loc => $tr) {
            $a->translateOrNew($loc)->fill($tr);
        }
        $a->save();
        $this->showForm = false;
        $this->editingId = null;
        $this->coverFile = null;
        $this->toast(__('messages.success'));
    }

    public function confirmDelete(int $id): void
    {
        $this->authorizePermission('articles.delete');
        $this->dispatch('confirm-delete', id: $id);
    }

    #[On('delete-confirmed')]
    public function delete(int $id): void
    {
        $this->authorizePermission('articles.delete');
        Article::findOrFail($id)->delete();
        $this->toast(__('messages.deleted'));
    }

    #[Layout('components.admin.layout', ['title' => 'Articles'])]
    public function render()
    {
        $this->authorizePermission('articles.view');
        $items = Article::query()
            ->searchTranslated($this->search, ['title'], ['slug'])
            ->tap(fn ($q) => $this->applySort($q))
            ->paginate($this->pageSize());

        return view('livewire.admin.articles.article-manager', compact('items'));
    }
}
