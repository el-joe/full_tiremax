<?php

namespace Tests\Feature;

use App\Support\ImageStore;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

class ImageStoreTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    private function decode(string $path): \Imagick
    {
        return new \Imagick(Storage::disk('public')->path($path));
    }

    public function test_jpg_becomes_a_capped_avif(): void
    {
        $path = ImageStore::put(UploadedFile::fake()->image('tire.jpg', 3000, 1500), 'products', 1600);

        $this->assertMatchesRegularExpression('#^products/[0-9a-f-]{36}\.avif$#', $path);
        Storage::disk('public')->assertExists(\App\Support\ImageStore::appTwin($path));
        $im = $this->decode($path);
        $this->assertSame('AVIF', $im->getImageFormat());
        $this->assertSame([1600, 800], [$im->getImageWidth(), $im->getImageHeight()]);

        // never upscaled
        $small = ImageStore::put(UploadedFile::fake()->image('small.jpg', 200, 100), 'products', 1600);
        $this->assertSame(200, $this->decode($small)->getImageWidth());
    }

    public function test_alpha_png_keeps_transparency(): void
    {
        $gd = imagecreatetruecolor(40, 40);
        imagesavealpha($gd, true);
        imagefill($gd, 0, 0, imagecolorallocatealpha($gd, 0, 0, 0, 127));
        imagefilledrectangle($gd, 20, 0, 39, 39, imagecolorallocate($gd, 255, 0, 0));
        imagepng($gd, $tmp = tempnam(sys_get_temp_dir(), 'png'));

        $im = $this->decode(ImageStore::put(new UploadedFile($tmp, 'logo.png', null, null, true), 'brands', 600));

        $this->assertLessThan(0.1, $im->getImagePixelColor(5, 5)->getColorValue(\Imagick::COLOR_ALPHA));
        $this->assertGreaterThan(0.9, $im->getImagePixelColor(30, 5)->getColorValue(\Imagick::COLOR_ALPHA));
    }

    public function test_svg_passes_through(): void
    {
        $svg = '<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>';
        $path = ImageStore::put(UploadedFile::fake()->createWithContent('logo.svg', $svg), 'brands', 600);

        $this->assertStringEndsWith('.svg', $path);
        $this->assertSame($svg, Storage::disk('public')->get($path));
    }

    public function test_fake_image_is_rejected(): void
    {
        $this->expectException(ValidationException::class);
        ImageStore::put(UploadedFile::fake()->createWithContent('photo.jpg', 'not an image'), 'products', 1600);
    }

    public function test_command_converts_referenced_files_once(): void
    {
        $disk = Storage::disk('public');
        $disk->put('avatars/me.jpg', UploadedFile::fake()->image('me.jpg', 900, 900)->getContent());
        $id = DB::table('admins')->insertGetId(['name' => 'A', 'email' => 'a@x.iq', 'password' => 'x', 'avatar' => 'avatars/me.jpg']);

        $this->artisan('images:to-avif', ['--dry-run' => true])->assertSuccessful();
        $this->assertSame('avatars/me.jpg', DB::table('admins')->where('id', $id)->value('avatar'));
        $disk->assertMissing('avatars/me.avif');

        $this->artisan('images:to-avif')->expectsOutputToContain('1 file(s)')->assertSuccessful();
        $this->assertSame('avatars/me.avif', DB::table('admins')->where('id', $id)->value('avatar'));
        $disk->assertExists('avatars/me.app.webp'); // copy the mobile app loads
        $this->assertSame(400, $this->decode('avatars/me.avif')->getImageWidth());
        $disk->assertExists('avatars/me.jpg'); // the original stays until --purge
        $modified = $disk->lastModified('avatars/me.avif');

        $this->artisan('images:to-avif')->expectsOutputToContain('0 file(s)')->assertSuccessful();
        $this->assertSame('avatars/me.avif', DB::table('admins')->where('id', $id)->value('avatar'));
        $this->assertSame($modified, $disk->lastModified('avatars/me.avif'));

        $this->artisan('images:to-avif', ['--purge' => true])->assertSuccessful();
        $disk->assertMissing('avatars/me.jpg');
        $disk->assertExists('avatars/me.avif');
    }
}
