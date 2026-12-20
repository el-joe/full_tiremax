<?php

namespace App\Console\Commands;

use App\Support\ImageStore;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class ImagesToAvif extends Command
{
    protected $signature = 'images:to-avif {--dry-run : Only print what would change} {--purge : Delete originals whose AVIF twin exists and is referenced}';
    protected $description = 'Convert every stored image referenced in the database to AVIF and rewrite its path';

    /** table, column, max width — same caps as the upload points */
    private const SOURCES = [
        ['product_images', 'path', 1600],
        ['products', 'video_poster', 1280],
        ['brands', 'logo', 600],
        ['brands', 'card_banner', 1920],
        ['vehicle_makes', 'logo', 600],
        ['services', 'image', 1600],
        ['services', 'video_poster', 1280],
        ['articles', 'cover', 1920],
        ['reviews', 'media', 1600],
        ['reviews', 'poster', 1280],
        ['admins', 'avatar', 400],
    ];

    /** social previews and browsers cannot read these as AVIF */
    public const KEEP_SETTINGS = ['favicon', 'og_image'];

    public function handle(): int
    {
        $disk = Storage::disk('public');
        $dry = (bool) $this->option('dry-run');

        // path => [width, [[table, column, id], ...]]
        $refs = [];
        $add = function (string $table, string $column, int $width, $rows) use (&$refs) {
            foreach ($rows as $row) {
                $refs[$row->$column][0] = max($refs[$row->$column][0] ?? 0, $width);
                $refs[$row->$column][1][] = [$table, $column, $row->id];
            }
        };
        foreach (self::SOURCES as [$table, $column, $width]) {
            $add($table, $column, $width, DB::table($table)->whereNotNull($column)->where($column, '!=', '')->get(['id', $column]));
        }
        $settings = DB::table('settings')->where('cast', 'image')->whereNotIn('key', self::KEEP_SETTINGS)->pluck('key', 'id');
        foreach ($settings as $id => $key) {
            $width = $key === 'logo' ? 600 : 1920;
            $add('settings', 'value', $width, DB::table('settings')->where('id', $id)->whereNotNull('value')->where('value', '!=', '')->get(['id', 'value']));
            $add('setting_translations', 'value', $width, DB::table('setting_translations')->where('setting_id', $id)->whereNotNull('value')->where('value', '!=', '')->get(['id', 'value']));
        }

        $rows = [];
        $files = $before = $after = 0;
        foreach ($refs as $path => [$width, $uses]) {
            $ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
            if ($ext === 'avif' && ! $dry && $disk->exists($path) && ! $disk->exists(ImageStore::appTwin($path))) {
                ImageStore::putAppTwin($disk->path($path), $path, $width); // images converted before the app copy existed
            }
            if ($ext === 'avif' || ! in_array($ext, ['jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'], true)) {
                continue; // already converted, SVG or a review video
            }
            if (! $disk->exists($path)) {
                $this->warn("Missing file, skipped: $path");
                continue;
            }
            $twin = preg_replace('/\.[^.\/]+$/', '.avif', $path);
            try {
                // a twin left by an earlier run is reused, so a second run never re-encodes
                $avif = $disk->exists($twin) ? $disk->get($twin) : ImageStore::encode($disk->path($path), $width);
            } catch (\Throwable $e) {
                $avif = null;
            }
            if ($avif === null) {
                $this->warn("Not a decodable image, skipped: $path");
                continue;
            }
            if (! $dry) {
                $disk->put($twin, $avif);
                ImageStore::putAppTwin($disk->path($path), $twin, $width);
                DB::transaction(function () use ($uses, $twin) {
                    foreach ($uses as [$table, $column, $id]) {
                        DB::table($table)->where('id', $id)->update([$column => $twin]);
                    }
                });
            }
            $files++;
            $before += $size = $disk->size($path);
            $after += strlen($avif);
            $rows[] = [$path, count($uses), $size, strlen($avif), $dry ? 'would convert' : 'converted'];
        }

        if ($this->option('purge')) {
            $referenced = $this->referencedPaths();
            foreach ($referenced as $path) {
                if (! str_ends_with($path, '.avif')) {
                    continue;
                }
                foreach (['jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp'] as $ext) {
                    $original = substr($path, 0, -4) . $ext;
                    if ($disk->exists($path) && $disk->exists($original) && ! in_array($original, $referenced, true)) {
                        $rows[] = [$original, 0, $disk->size($original), 0, $dry ? 'would purge' : 'purged'];
                        $dry || $disk->delete($original);
                    }
                }
            }
        }

        $this->table(['File', 'Refs', 'Bytes before', 'Bytes after', 'Action'], $rows);
        $this->info(sprintf('%d file(s): %d → %d bytes%s', $files, $before, $after, $before ? sprintf(' (-%d%%)', round(100 - $after / $before * 100)) : ''));

        if (! $dry && $files) {
            // query-builder updates skip the Setting model events that normally flush these
            \App\Services\PublicSettings::flush();
            \App\Support\MailSettings::flush();
        }

        return self::SUCCESS;
    }

    private function referencedPaths(): array
    {
        $paths = [];
        foreach ([...self::SOURCES, ['settings', 'value'], ['setting_translations', 'value']] as [$table, $column]) {
            $paths = [...$paths, ...DB::table($table)->whereNotNull($column)->pluck($column)->all()];
        }

        return array_unique($paths);
    }
}
