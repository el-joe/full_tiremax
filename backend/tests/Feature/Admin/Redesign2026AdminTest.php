<?php

namespace Tests\Feature\Admin;

use App\Livewire\Admin\Offers\OfferManager;
use App\Livewire\Admin\Products\ProductForm;
use App\Livewire\Admin\Reviews\ReviewManager;
use App\Livewire\Admin\Services\ServiceManager;
use App\Livewire\Admin\Settings\SettingManager;
use App\Models\Offer;
use App\Models\Product;
use App\Models\Review;
use App\Models\Service;
use App\Models\Setting;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

/** Admin side of the 2026-12 redesign: media uploads, experiences, service page, first-order offer, checkout settings. */
class Redesign2026AdminTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    public function test_product_video_and_cover_upload_replace_and_remove(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['products.update']);
        $p = Product::factory()->create(['type' => Product::TYPE_ACCESSORY]);

        Livewire::test(ProductForm::class, ['productId' => $p->id])
            ->set('videoFile', UploadedFile::fake()->create('clip.pdf', 10, 'application/pdf'))->call('save')->assertHasErrors('videoFile');

        Livewire::test(ProductForm::class, ['productId' => $p->id])
            ->set('videoFile', UploadedFile::fake()->create('clip.mp4', 100, 'video/mp4'))
            ->set('posterFile', UploadedFile::fake()->image('cover.jpg'))
            ->call('save')->assertHasNoErrors();
        $first = $p->fresh()->video;
        Storage::disk('public')->assertExists([$first, $p->fresh()->video_poster]);
        $this->assertSame(Product::TYPE_ACCESSORY, $p->fresh()->type); // an add-on saves without tyre / battery specs

        Livewire::test(ProductForm::class, ['productId' => $p->id])
            ->set('videoFile', UploadedFile::fake()->create('new.mp4', 100, 'video/mp4'))->call('save')->assertHasNoErrors();
        Storage::disk('public')->assertMissing($first);

        Livewire::test(ProductForm::class, ['productId' => $p->id])->assertSee(__('messages.admin.media.product_video'))->call('removeMedia', 'video');
        $this->assertNull($p->fresh()->video);
        $this->assertNotNull($p->fresh()->video_poster);
    }

    public function test_admin_writes_an_experience_with_media_and_hides_it(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['reviews.view', 'reviews.create', 'reviews.update', 'reviews.moderate', 'reviews.delete']);
        $p = Product::factory()->create();

        Livewire::test(ReviewManager::class)->call('openCreate')
            ->set('form.product_id', $p->id)->set('form.author_name', 'أبو علي')->set('form.kind', 'chat')
            ->call('save')->assertHasErrors('mediaFile') // a chat screenshot needs its image
            ->set('mediaFile', UploadedFile::fake()->image('chat.png'))
            ->call('save')->assertHasNoErrors();

        $r = Review::sole();
        $this->assertSame(['chat', 'أبو علي', true], [$r->kind, $r->author_name, $r->is_approved]);
        Storage::disk('public')->assertExists($r->media);
        $this->getJson("/api/v1/reviews/{$p->id}?kind=chat")->assertJsonPath('data.0.author_name', 'أبو علي');

        Livewire::test(ReviewManager::class)->call('edit', $r->id)->set('form.comment', 'خدمة سريعة')->call('save')->assertHasNoErrors();
        $this->assertSame('خدمة سريعة', $r->fresh()->comment);

        Livewire::test(ReviewManager::class)->call('reject', $r->id);
        $this->getJson("/api/v1/reviews/{$p->id}")->assertJsonCount(0, 'data');
        Livewire::test(ReviewManager::class)->call('delete', $r->id);
        Storage::disk('public')->assertMissing($r->media);
    }

    public function test_service_page_fields_first_order_flag_and_checkout_settings(): void
    {
        Storage::fake('public');
        $this->actingAsAdmin(['services.view', 'services.update', 'offers.view', 'offers.create', 'settings.view', 'settings.update']);
        $s = Service::factory()->create();

        Livewire::test(ServiceManager::class)->call('edit', $s->id)
            ->set('form.translations.ar.long_description', 'وصف طويل')
            ->call('addFaq', 'ar')
            ->call('save')->assertHasErrors('form.translations.ar.faqs.0.question')
            ->set('form.translations.ar.faqs.0.question', 'كم المدة؟')->set('form.translations.ar.faqs.0.answer', 'نصف ساعة')
            ->set('videoFile', UploadedFile::fake()->create('s.mp4', 100, 'video/mp4'))
            ->call('save')->assertHasNoErrors();
        $s = $s->fresh();
        $this->assertEquals([['question' => 'كم المدة؟', 'answer' => 'نصف ساعة']], $s->translate('ar')->faqs);
        $this->assertSame('وصف طويل', $s->translate('ar')->long_description);
        Storage::disk('public')->assertExists($s->video);

        Livewire::test(OfferManager::class)->call('openCreate')
            ->set('form.code', 'MAX5')->set('form.discount_value', 5)->set('form.first_order_only', true)
            ->set('form.translations.ar.title', 'أول طلب')->set('form.translations.en.title', 'First order')
            ->call('save')->assertHasNoErrors();
        $this->assertTrue(Offer::where('code', 'MAX5')->firstOrFail()->first_order_only);

        $id = Setting::where('key', 'welcome_offer_code')->value('id');
        Livewire::test(SettingManager::class)->set('tab', 'checkout')
            ->assertSee(__('messages.admin.setting_keys.installation_fee_per_tire'))
            ->set("form.$id.value", 'MAX5')->call('saveGroup', 'checkout')->assertHasNoErrors();
        $this->getJson('/api/v1/offers/welcome')->assertJsonPath('data.code', 'MAX5');
        $this->assertSame(5000, (int) Setting::getValue('checkout', 'installation_fee_per_tire'));
    }
}
