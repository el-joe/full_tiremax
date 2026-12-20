<?php

namespace App\Livewire\Admin\Reviews;

use App\Livewire\Concerns\WithCrudList;
use App\Models\Review;
use Livewire\Attributes\Layout;
use Livewire\Attributes\On;
use Livewire\Attributes\Url;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;
use Livewire\Component;
use Livewire\WithFileUploads;

class ReviewManager extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;

    use WithCrudList, WithFileUploads;

    #[Url(as: 'status', keep: false)]
    public string $status = 'pending';
    #[Url(as: 'rating', keep: false)]
    public string $rating = '';
    #[Url(as: 'type', keep: false)]
    public string $typeFilter = '';
    #[Url(as: 'product', keep: false)]
    public ?int $productFilter = null;

    protected array $filterKeys = ['status', 'rating', 'typeFilter', 'productFilter'];
    protected array $sortable = ['id', 'rating', 'created_at'];



    /** Customer experience written by the admin: a text, a chat screenshot, a photo or a video of a product. */
    public bool $showForm = false;
    public array $form = ['product_id' => null, 'author_name' => '', 'rating' => 5, 'comment' => '', 'kind' => 'text', 'is_approved' => true];
    public $mediaFile = null;
    public $posterFile = null;
    public ?string $existingMedia = null;
    public ?string $existingPoster = null;

    protected function rules(): array
    {
        $video = $this->form['kind'] === 'video';

        return [
            'form.product_id' => ['required', 'integer', 'exists:products,id'],
            'form.author_name' => ['nullable', 'string', 'max:120'],
            'form.rating' => ['required', 'integer', 'between:1,5'],
            'form.comment' => ['nullable', 'string', 'max:1000'],
            'form.kind' => ['required', Rule::in(Review::KINDS)],
            // chat / photo need an image, video needs a video file (Livewire's own upload cap is 12 MB)
            'mediaFile' => [Rule::requiredIf($this->form['kind'] !== 'text' && !$this->existingMedia), 'nullable', 'file',
                ...($video ? ['mimetypes:video/mp4,video/webm', 'max:12288'] : ['mimes:jpg,jpeg,png,webp,avif', 'max:4096'])],
            'posterFile' => ['nullable', 'mimes:jpg,jpeg,png,webp,avif', 'max:2048'],
        ];
    }

    public function openCreate(): void
    {
        $this->authorizePermission('reviews.create');
        $this->reset('form', 'editingId', 'mediaFile', 'posterFile', 'existingMedia', 'existingPoster');
        $this->form['product_id'] = $this->productFilter;
        $this->showForm = true;
    }

    public function edit(int $id): void
    {
        $this->authorizePermission('reviews.update');
        $r = Review::with('customer')->findOrFail($id);
        $this->reset('mediaFile', 'posterFile');
        $this->editingId = $id;
        $this->existingMedia = $r->media;
        $this->existingPoster = $r->poster;
        $this->form = [
            'product_id' => $r->product_id,
            'author_name' => (string) $r->author_name,
            'rating' => $r->rating,
            'comment' => (string) $r->comment,
            'kind' => $r->kind,
            'is_approved' => (bool) $r->is_approved,
        ];
        $this->showForm = true;
    }

    public function save(): void
    {
        $this->authorizePermission($this->editingId ? 'reviews.update' : 'reviews.create');
        $this->validate();

        $r = $this->editingId ? Review::findOrFail($this->editingId) : new Review(['type' => Review::TYPE_CUSTOMER]);
        foreach (['media' => 'mediaFile', 'poster' => 'posterFile'] as $column => $upload) {
            if ($this->$upload) {
                Storage::disk('public')->delete((string) $r->$column);
                // a video passes through unchanged; the width cap only applies to images
                $r->$column = \App\Support\ImageStore::put($this->$upload, 'reviews', $column === 'poster' ? 1280 : 1600);
            }
        }
        $r->fill([
            'product_id' => (int) $this->form['product_id'],
            'author_name' => trim((string) $this->form['author_name']) ?: null,
            'rating' => (int) $this->form['rating'],
            'comment' => trim((string) $this->form['comment']) ?: null,
            'kind' => $this->form['kind'],
            'is_approved' => (bool) $this->form['is_approved'],
        ])->save();

        $this->showForm = false;
        $this->reset('editingId', 'mediaFile', 'posterFile');
        $this->toast(__('messages.success'));
    }

    /** @param string $column media | poster */
    public function removeMedia(string $column): void
    {
        $this->authorizePermission('reviews.update');
        abort_unless(in_array($column, ['media', 'poster'], true), 404);
        $r = Review::findOrFail($this->editingId);
        Storage::disk('public')->delete((string) $r->$column);
        // an experience without its file is a plain text review
        $r->update([$column => null] + ($column === 'media' ? ['kind' => 'text'] : []));
        $this->{$column === 'media' ? 'existingMedia' : 'existingPoster'} = null;
        $this->form['kind'] = $r->kind;
    }

    public function updatingStatus(): void
    {
        $this->resetPage();
    }

    public function approve(int $id): void
    {
        $this->authorizePermission('reviews.moderate');
        Review::findOrFail($id)->update(['is_approved' => true]);
        $this->toast(__('messages.success'));
    }

    public function reject(int $id): void
    {
        $this->authorizePermission('reviews.moderate');
        Review::findOrFail($id)->update(['is_approved' => false]);
        $this->toast(__('messages.success'));
    }

    public function confirmDelete(int $id): void
    {
        $this->authorizePermission('reviews.delete');
        $this->dispatch('confirm-delete', id: $id);
    }

    #[On('delete-confirmed')]
    public function delete(int $id): void
    {
        $this->authorizePermission('reviews.delete');
        $review = Review::findOrFail($id);
        Storage::disk('public')->delete(array_filter([$review->media, $review->poster]));
        $review->delete();
        $this->toast(__('messages.deleted'));
    }

    #[Layout('components.admin.layout', ['title' => 'Reviews'])]
    public function render()
    {
        $this->authorizePermission('reviews.view');
        $reviews = Review::query()
            ->with(['customer', 'product.translations'])
            ->when($this->status === 'pending', fn ($q) => $q->whereNull('is_approved'))
            ->when($this->status === 'approved', fn ($q) => $q->where('is_approved', true))
            ->when($this->status === 'rejected', fn ($q) => $q->where('is_approved', false))
            ->when(is_numeric($this->rating), fn ($q) => $q->where('rating', (int) $this->rating))
            ->when($this->typeFilter !== '', fn ($q) => $q->where('type', $this->typeFilter))
            ->when($this->productFilter, fn ($q) => $q->where('product_id', $this->productFilter))
            ->when($this->search !== '', fn ($q) => $q->where(fn ($qb) => $qb
                ->whereHas('customer', fn ($c) => $c->where('name', 'like', "%{$this->search}%"))
                ->orWhereHas('product', fn ($p) => $p->searchTranslated($this->search, ['name'], ['sku']))
                ->orWhere('comment', 'like', "%{$this->search}%")))
            ->tap(fn ($q) => $this->applySort($q))
            ->paginate($this->pageSize());

        // shortcut: the picker lists every product, move to server-side search past a few thousand (same as offers)
        $products = $this->showForm
            ? \App\Models\Product::with('translations')->get(['id', 'sku'])->map(fn ($p) => ['value' => $p->id, 'label' => "{$p->name} ({$p->sku})"])->all()
            : [];

        return view('livewire.admin.reviews.review-manager', compact('reviews', 'products'));
    }
}
