<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreReviewRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            // reviews can only be written from a delivered order the customer owns
            'order_id' => ['required', 'integer', 'exists:orders,id'],
            'rating' => ['required', 'integer', 'min:1', 'max:5'],
            'comment' => ['nullable', 'string', 'max:1000'],
            // a photo (4 MB) or a short video (20 MB) of the product in use
            'media' => ['nullable', 'file', 'mimes:jpg,jpeg,png,webp,avif,mp4,webm', 'max:20480', function ($attr, $file, $fail) {
                if (str_starts_with((string) $file->getMimeType(), 'image/') && $file->getSize() > 4096 * 1024) {
                    $fail(__('validation.max.file', ['attribute' => $attr, 'max' => 4096]));
                }
            }],
        ];
    }
}
