<?php

namespace Tests\Feature\Admin;

use App\Livewire\Admin\Settings\SettingManager;
use App\Models\Setting;
use App\Services\PublicSettings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

class SettingsGroupSaveTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    public function test_one_save_persists_every_input_of_the_section(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['settings.view', 'settings.update']);
        $id = fn (string $k) => Setting::where('key', $k)->value('id');

        Livewire::test(SettingManager::class)
            ->set("form.{$id('announcement_text')}.ar", 'نص أ | نص ب')
            ->set("form.{$id('announcement_text')}.en", 'Text A | Text B')
            ->set("form.{$id('announcement_enabled')}.value", true)
            ->set("form.{$id('installments_count')}.value", '6')
            ->set("imageFiles.{$id('why_us_image_1')}", UploadedFile::fake()->image('why.jpg', 400, 300))
            ->call('saveGroup', 'home')
            ->assertHasNoErrors();

        $s = PublicSettings::get('ar');
        $this->assertSame('نص أ | نص ب', $s['announcement_text']);
        $this->assertTrue($s['announcement_enabled']);
        $this->assertSame(6, (int) $s['installments_count']);
        $this->assertNotNull($s['why_us_image_1']);
        $this->assertSame('Text A | Text B', PublicSettings::get('en')['announcement_text']);
    }

    public function test_saving_a_section_requires_update_permission(): void
    {
        $this->actingAsAdmin(['settings.view']);
        Livewire::test(SettingManager::class)->call('saveGroup', 'home')->assertForbidden();
    }

    public function test_hero_video_file_can_be_uploaded_and_is_exposed(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['settings.view', 'settings.update']);
        $id = fn (string $k) => Setting::where('key', $k)->value('id');

        Livewire::test(SettingManager::class)
            ->set("form.{$id('hero_media_type')}.value", 'video')
            ->set("imageFiles.{$id('hero_video')}", UploadedFile::fake()->create('hero.mp4', 500, 'video/mp4'))
            ->call('saveGroup', 'home')
            ->assertHasNoErrors();

        $s = PublicSettings::get('ar');
        $this->assertSame('video', $s['hero_media_type']);
        $this->assertStringContainsString('/storage/settings/', $s['hero_video']);

        // a non-video file is rejected
        Livewire::test(SettingManager::class)
            ->set("imageFiles.{$id('hero_video')}", UploadedFile::fake()->create('x.pdf', 10, 'application/pdf'))
            ->call('saveGroup', 'home')
            ->assertHasErrors("imageFiles.{$id('hero_video')}");
    }
}
