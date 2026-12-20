<?php

namespace App\Support;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/** The one door for image uploads: every raster image is stored as a width-capped AVIF. */
class ImageStore
{
    private const DECODERS = [IMAGETYPE_JPEG => 'jpeg', IMAGETYPE_PNG => 'png', IMAGETYPE_WEBP => 'webp', IMAGETYPE_GIF => 'gif', IMAGETYPE_AVIF => 'avif', IMAGETYPE_BMP => 'bmp'];
    private const EXTENSIONS = ['jpg', 'jpeg', 'png', 'webp', 'gif', 'avif', 'bmp'];

    public static function put(UploadedFile $file, string $dir, int $maxWidth, string $disk = 'public'): string
    {
        $mime = (string) $file->getMimeType();
        // the client extension counts too: a text file named .jpg must be rejected, not stored as-is
        $raster = str_starts_with($mime, 'image/') || in_array(strtolower($file->getClientOriginalExtension()), self::EXTENSIONS, true);
        if (! $raster || $mime === 'image/svg+xml') {
            return $file->store($dir, $disk);
        }

        try {
            $avif = self::encode($file->getRealPath(), $maxWidth);
        } catch (\Throwable $e) {
            // an upload never fails because of optimisation
            Log::warning('ImageStore: AVIF encoding failed, original kept', ['file' => $file->getClientOriginalName(), 'error' => $e->getMessage()]);

            return $file->store($dir, $disk);
        }
        if ($avif === null) {
            throw ValidationException::withMessages(['file' => __('validation.image', ['attribute' => 'file'])]);
        }

        $path = $dir . '/' . Str::uuid() . '.avif';
        Storage::disk($disk)->put($path, $avif);
        self::putAppTwin($file->getRealPath(), $path, $maxWidth, $disk);

        return $path;
    }

    /** The mobile app cannot decode AVIF before Android 12 / iOS 16: it loads this WebP copy instead. */
    public static function appTwin(string $avifPath): string
    {
        return substr($avifPath, 0, -5) . '.app.webp';
    }

    public static function putAppTwin(string $source, string $avifPath, int $maxWidth, string $disk = 'public'): void
    {
        try {
            $webp = self::encode($source, $maxWidth, 'webp');
            $webp === null || Storage::disk($disk)->put(self::appTwin($avifPath), $webp);
        } catch (\Throwable $e) {
            Log::warning('ImageStore: WebP copy for the app failed', ['path' => $avifPath, 'error' => $e->getMessage()]);
        }
    }

    /** Encoded bytes (AVIF by default), or null when the file does not decode as a raster image. Throws when encoding fails. */
    public static function encode(string $path, int $maxWidth, string $format = 'avif'): ?string
    {
        $decoder = self::DECODERS[@getimagesize($path)[2] ?? 0] ?? null;
        if (! $decoder) {
            return null;
        }
        $im = new \Imagick();
        try {
            // explicit decoder: file content can never pick another ImageMagick coder; [0] = first frame of a GIF
            $im->readImage("$decoder:{$path}[0]");
        } catch (\ImagickException) {
            return null;
        }
        $im->autoOrient();
        if ($im->getImageWidth() > $maxWidth) {
            $im->thumbnailImage($maxWidth, 0);
        }
        $im->stripImage();
        $im->setImageFormat($format);
        $im->setImageCompressionQuality($format === 'avif' ? 60 : 78);
        $im->setOption('heic:speed', '6');

        return $im->getImageBlob();
    }
}
