<?php

namespace Tests\Feature\Admin;

use App\Livewire\Admin\Products\ProductImport;
use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\TireSize;
use App\Models\TireSpecOption;
use App\Services\ProductImport\ImportFileException;
use App\Services\ProductImport\ProductImporter;
use App\Services\ProductImport\ProductImportSchema;
use App\Services\ProductImport\ProductImportTemplate;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use PhpOffice\PhpSpreadsheet\IOFactory;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use Tests\TestCase;

class ProductImportTest extends TestCase
{
    use ActingAsAdmin, RefreshDatabase;

    /** Writes a real xlsx: $headers are column keys (Arabic labels), $rows are lists of cell values. */
    private function sheet(array $keys, array $rows, string $locale = 'ar'): string
    {
        $book = new Spreadsheet();
        $s = $book->getActiveSheet();
        foreach ($keys as $i => $k) {
            $s->setCellValue([$i + 1, 1], ProductImportSchema::label($k, $locale));
        }
        foreach ($rows as $r => $row) {
            foreach ($row as $i => $v) {
                $s->setCellValue([$i + 1, $r + 2], $v);
            }
        }
        $path = tempnam(sys_get_temp_dir(), 'imp') . '.xlsx';
        (new Xlsx($book))->save($path);

        return $path;
    }

    private const CORE = ['brand', 'pattern', 'size', 'origin', 'year', 'price'];

    private function importFile(string $path, string $mode = ProductImporter::MODE_UPSERT, int $stock = 0): array
    {
        $i = new ProductImporter();
        $plan = $i->plan($i->read($path)['rows'], $mode, $stock);

        return [$plan, $i->apply($plan)];
    }

    public function test_template_has_required_and_optional_columns_and_only_required_examples(): void
    {
        $this->actingAsAdmin(['products.import']);
        $res = $this->get(route('admin.products.import'))->assertOk();
        $book = (new ProductImportTemplate())->build('ar');
        $this->assertSame(3, $book->getSheetCount());

        $s = $book->getSheet(0);
        $cols = array_keys(ProductImportSchema::columns());
        foreach ($cols as $i => $key) {
            $def = ProductImportSchema::columns()[$key];
            $fill = $s->getCell([$i + 1, 1])->getStyle()->getFill()->getStartColor()->getRGB();
            $isRequired = $def['required'] === true || $def['required'] === 'tire';
            $this->assertSame($isRequired ? 'FACC15' : ($def['required'] === 'battery' ? 'FDE68A' : 'E5E7EB'), $fill, $key);
            $this->assertSame($isRequired, str_ends_with((string) $s->getCell([$i + 1, 1])->getValue(), '*'), $key);
            // example rows: required columns filled, optional ones empty
            foreach ([2, 3, 4] as $row) {
                $v = $s->getCell([$i + 1, $row])->getValue();
                $isRequired ? $this->assertNotEmpty($v, "$key row $row") : $this->assertTrue($v === null || $v === '', "$key row $row should be empty");
            }
        }
        // the client's sample headers are the first six columns, in order
        $this->assertSame(['الماركة *', 'النقشة *', 'القياس *', 'المنشأ *', 'الإنتاج *', 'السعر *'], array_map(fn ($i) => $s->getCell([$i, 1])->getValue(), range(1, 6)));
    }

    public function test_template_download_is_a_valid_xlsx_that_imports_cleanly(): void
    {
        $this->actingAsAdmin(['products.import']);
        Livewire::test(ProductImport::class)->call('downloadTemplate')->assertFileDownloaded('products-import-template.xlsx');

        $path = tempnam(sys_get_temp_dir(), 'tpl') . '.xlsx';
        (new Xlsx((new ProductImportTemplate())->build('en')))->save($path);
        $i = new ProductImporter();
        $read = $i->read($path);
        $plan = $i->plan($read['rows']);
        $this->assertSame(3, $plan['stats']['total']);
        $this->assertSame(0, $plan['stats']['error'], json_encode(array_column($plan['rows'], 'errors')));
        $this->assertSame([], $read['ignored']);
    }

    public function test_import_creates_products_and_everything_related(): void
    {
        Brand::create(['slug' => 'dunlop', 'is_active' => true, 'country' => null, 'ar' => ['name' => 'دنلوب'], 'en' => ['name' => 'Dunlop']]);
        $path = $this->sheet([...self::CORE, 'category'], [
            ['DUNLOP', 'PT5', '265/65R17', 'اليابان', 2026, '200,000', 'كفرات الدفع الرباعي'],
            ['SAILUN', 'SV57', '225/65R17', 'الصين', 2026, 95000, 'كفرات الدفع الرباعي'],
        ]);
        [$plan, $res] = $this->importFile($path, ProductImporter::MODE_UPSERT, 8);

        $this->assertSame(['create' => 2, 'update' => 0, 'error' => 0], ['create' => $plan['stats']['create'], 'update' => $plan['stats']['update'], 'error' => $plan['stats']['error']]);
        $this->assertSame(2, $res['created']);

        // existing brand matched by name in any language and given its country; new brand created
        $dunlop = Brand::whereHas('translations', fn ($q) => $q->where('name', 'Dunlop'))->first();
        $this->assertSame('اليابان', $dunlop->country);
        $this->assertSame(2, Brand::count()); // Dunlop matched case-insensitively (no duplicate), SAILUN added
        $sailun = Brand::whereHas('translations', fn ($q) => $q->where('name', 'SAILUN'))->firstOrFail();
        $this->assertSame('الصين', $sailun->country);
        $this->assertTrue($sailun->is_active);

        $p = Product::where('sku', 'DUNLOP-PT5-265-65-R17-2026')->firstOrFail();
        $this->assertEquals(200000, $p->price);
        $this->assertSame(2026, (int) $p->manufacture_year);
        $this->assertSame(8, (int) $p->stock);
        $this->assertTrue((bool) $p->is_active);
        $this->assertSame('DUNLOP PT5 265/65R17', $p->translate('ar')->name);
        $this->assertSame('PT5', $p->translate('en')->pattern_name);
        $this->assertSame([265, 65, 17], [(int) $p->tireSpec->width, (int) $p->tireSpec->aspect_ratio, (int) $p->tireSpec->rim_diameter]);
        $this->assertSame('كفرات الدفع الرباعي', Category::find($p->category_id)->translate('ar')->name);
        $this->assertSame(1, Category::whereHas('translations', fn ($q) => $q->where('name', 'كفرات الدفع الرباعي'))->count());

        // spec option lists + the vehicle-selectable size list got the new values (225 and 265 widths, rim 17…)
        foreach ([['width', '225'], ['width', '265'], ['aspect_ratio', '65'], ['rim_diameter', '17']] as [$t, $v]) {
            $this->assertTrue(TireSpecOption::ofType($t)->where('value', $v)->where('is_active', true)->exists(), "$t $v");
        }
        $this->assertTrue(TireSize::where(['width' => 225, 'aspect_ratio' => 65, 'rim_diameter' => 17])->exists());
    }

    public function test_second_import_updates_only_filled_cells_or_skips_in_create_only_mode(): void
    {
        $first = $this->sheet([...self::CORE, 'stock', 'sale_price'], [['DUNLOP', 'PT5', '265/65R17', 'اليابان', 2026, 200000, 12, 180000]]);
        $this->importFile($first);

        // price changes, stock cell left empty → stock and sale price stay
        $second = $this->sheet([...self::CORE, 'stock'], [['DUNLOP', 'PT5', '265/65R17', 'اليابان', 2026, 210000, null]]);
        [$plan, $res] = $this->importFile($second);
        $this->assertSame(1, $plan['stats']['update']);
        $this->assertSame(1, $res['updated']);
        $p = Product::where('sku', 'DUNLOP-PT5-265-65-R17-2026')->firstOrFail();
        $this->assertEquals(210000, $p->price);
        $this->assertSame(12, (int) $p->stock);
        $this->assertEquals(180000, $p->sale_price);
        $this->assertSame(1, Product::count());

        $third = $this->sheet(self::CORE, [['DUNLOP', 'PT5', '265/65R17', 'اليابان', 2026, 999000]]);
        [$plan, $res] = $this->importFile($third, ProductImporter::MODE_CREATE_ONLY);
        $this->assertSame(1, $plan['stats']['skip']);
        $this->assertSame(1, $res['skipped']);
        $this->assertEquals(210000, $p->fresh()->price);

        // a different production year is a different product
        $this->importFile($this->sheet(self::CORE, [['DUNLOP', 'PT5', '265/65R17', 'اليابان', 2025, 150000]]));
        $this->assertSame(2, Product::count());
    }

    public function test_every_row_problem_is_reported_in_plain_language_and_nothing_is_written_for_it(): void
    {
        app()->setLocale('en');
        $rows = [
            ['', 'PT5', '265/65R17', 'Japan', 2026, 100000],                 // 2  brand missing
            ['DUNLOP', 'PT5', '999/99R99', 'Japan', 2026, 100000],           // 3  bad size
            ['DUNLOP', 'PT5', '265/65R17', 'Japan', 1850, 100000],           // 4  bad year
            ['DUNLOP', 'PT5', '265/65R17', 'Japan', 2026, 'abc'],         // 5  price not a number
            ['DUNLOP', 'PT5', '265/65R17', 'Japan', 2026, 0],             // 6  price must be > 0
            ['DUNLOP', 'AT5', '285/60R18', '', 2026, 100000],                // 7  origin missing
            ['DUNLOP', 'ST1', '205/55R16', 'Japan', 2026, 100000],           // 8  ok
            ['DUNLOP', 'ST1', '205/55R16', 'Japan', 2026, 100000],           // 9  duplicate of 8
        ];
        $path = $this->sheet(self::CORE, $rows);
        [$plan] = $this->importFile($path);

        $by = fn (int $n) => implode(' | ', $plan['rows'][$n]['errors']);
        $this->assertStringContainsString('Brand', $by(2));
        $this->assertStringContainsString('Invalid size', $by(3));
        $this->assertStringContainsString('Invalid production year', $by(4));
        $this->assertStringContainsString('must be a number', $by(5));
        $this->assertStringContainsString('at least 1,000', $by(6));
        $this->assertStringContainsString('Origin', $by(7));
        $this->assertSame('create', $plan['rows'][8]['action']);
        $this->assertStringContainsString('Duplicate in the file (same as row 8)', $by(9));
        $this->assertSame(1, Product::count());
    }

    public function test_numbers_and_flags_accept_arabic_digits_separators_and_words(): void
    {
        $this->assertSame(200000.0, ProductImporter::toNumber('200,000'));
        $this->assertSame(200000.0, ProductImporter::toNumber('٢٠٠٬٠٠٠'));
        $this->assertSame(95500.5, ProductImporter::toNumber('95 500.5 IQD'));
        $this->assertNull(ProductImporter::toNumber('12abc'));
        $this->assertTrue(ProductImporter::toBool('نعم'));
        $this->assertFalse(ProductImporter::toBool('لا'));
        $this->assertNull(ProductImporter::toBool('maybe'));
        $this->assertSame('all_season', ProductImporter::toUsage('جميع الفصول'));
        $this->assertSame('battery', ProductImporter::toType('بطارية'));
    }

    public function test_batteries_need_ampere_hour_and_tire_load_speed_come_from_the_size_cell(): void
    {
        app()->setLocale('en');
        $path = $this->sheet([...self::CORE, 'type', 'ampere_hour'], [
            ['Varta', 'Blue', '', 'Germany', 2026, 70000, 'battery', 60],
            ['Varta', 'Silver', '', 'Germany', 2026, 90000, 'battery', null],
            ['Bridgestone', 'T005', '205/55R16 91V', 'Japan', 2026, 80000, null, null],
        ]);
        [$plan] = $this->importFile($path);
        $this->assertSame('create', $plan['rows'][2]['action']);
        $this->assertStringContainsString('required', implode('', $plan['rows'][3]['errors']));
        $battery = Product::where('type', 'battery')->firstOrFail();
        $this->assertSame(60, (int) $battery->batterySpec->ampere_hour);
        $this->assertSame(12, (int) $battery->batterySpec->voltage);
        $tire = Product::where('type', 'tire')->firstOrFail();
        $this->assertSame('91', (string) $tire->tireSpec->load_index);
        $this->assertSame('V', $tire->tireSpec->speed_rating);
    }

    public function test_english_headers_and_synonyms_work_and_missing_required_columns_are_named(): void
    {
        $en = $this->sheet(self::CORE, [['DUNLOP', 'PT5', '265/65R17', 'Japan', 2026, 100]], 'en');
        $this->assertCount(1, (new ProductImporter())->read($en)['rows']);

        $missing = $this->sheet(['brand', 'pattern', 'size'], [['DUNLOP', 'PT5', '265/65R17']]);
        app()->setLocale('en');
        try {
            (new ProductImporter())->read($missing);
            $this->fail('expected ImportFileException');
        } catch (ImportFileException $e) {
            $this->assertStringContainsString('Price', $e->getMessage());
            $this->assertStringContainsString('Production year', $e->getMessage());
        }
    }

    public function test_livewire_flow_upload_preview_confirm_and_error_report(): void
    {
        Storage::fake('local');
        $this->actingAsAdmin(['products.import']);
        $path = $this->sheet(self::CORE, [
            ['DUNLOP', 'PT5', '265/65R17', 'اليابان', 2026, 200000],
            ['SAILUN', 'SV57', 'oops', 'الصين', 2026, 95000],
        ]);
        $upload = UploadedFile::fake()->createWithContent('products.xlsx', file_get_contents($path));

        $c = Livewire::test(ProductImport::class)->set('file', $upload);
        $c->assertSet('summary.stats.total', 2)->assertSet('summary.stats.create', 1)->assertSet('summary.stats.error', 1);
        $this->assertSame(0, Product::count()); // preview writes nothing

        $c->call('import');
        $c->assertSet('result.created', 1)->assertSet('result.skipped', 1);
        $this->assertSame(1, Product::count());
        $c->call('downloadErrors')->assertFileDownloaded('products-import-errors.xlsx');
        $this->assertDatabaseHas('audit_logs', ['action' => 'products.imported']);
        $this->assertSame([], Storage::disk('local')->files('imports')); // uploaded file removed
    }

    public function test_bad_uploads_are_rejected_politely(): void
    {
        Storage::fake('local');
        $this->actingAsAdmin(['products.import']);
        Livewire::test(ProductImport::class)
            ->set('file', UploadedFile::fake()->create('virus.exe', 10, 'application/octet-stream'))
            ->assertSet('summary', [])->assertNotSet('fileError', null);

        $empty = $this->sheet(self::CORE, []);
        Livewire::test(ProductImport::class)
            ->set('file', UploadedFile::fake()->createWithContent('empty.xlsx', file_get_contents($empty)))
            ->assertNotSet('fileError', null);
    }

    public function test_import_needs_the_import_permission(): void
    {
        $this->actingAsAdmin(['products.view']);
        $this->get(route('admin.products.import'))->assertForbidden();
        Livewire::test(ProductImport::class)->assertForbidden();
    }

    public function test_a_new_brand_used_by_many_rows_is_created_once(): void
    {
        $path = $this->sheet(self::CORE, [
            ['NEWBRAND', 'A1', '205/55R16', 'China', 2026, 100000],
            ['newbrand', 'A2', '215/55R16', 'China', 2026, 110000],
            ['NewBrand ', 'A3', '225/55R16', 'China', 2026, 120000],
        ]);
        [, $res] = $this->importFile($path);
        $this->assertSame(3, $res['created']);
        $this->assertSame(1, Brand::count());
        $this->assertSame(1, $res['new']['brands']);
        $this->assertSame(1, TireSpecOption::ofType('rim_diameter')->where('value', '16')->count());
    }
}
