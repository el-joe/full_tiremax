<?php

namespace App\Livewire\Admin\Products;

use App\Models\AuditLog;
use App\Services\ProductImport\ImportFileException;
use App\Services\ProductImport\ProductImporter;
use App\Services\ProductImport\ProductImportSchema;
use App\Services\ProductImport\ProductImportTemplate;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Livewire\Attributes\Layout;
use Livewire\Attributes\Locked;
use Livewire\Component;
use Livewire\WithFileUploads;
use PhpOffice\PhpSpreadsheet\Cell\DataType;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;

/** Admin → Products → Import from Excel: download template → upload → preview (nothing written) → confirm → report. */
class ProductImport extends Component
{
    use \App\Livewire\Concerns\AuthorizesAdmin;
    use WithFileUploads;

    private const PER_PAGE = 25;

    public $file = null;

    #[Locked]
    public string $storedPath = '';
    #[Locked]
    public string $planKey = '';
    #[Locked]
    public string $errorsKey = '';

    public string $mode = ProductImporter::MODE_UPSERT;
    public int $defaultStock = 0;

    public ?string $fileError = null;
    public array $summary = [];
    public array $result = [];
    public string $filter = 'all';
    public int $page = 1;

    public function mount(): void
    {
        $this->authorizePermission('products.import');
    }

    // ── template ─────────────────────────────────────────────────────────────

    public function downloadTemplate()
    {
        $this->authorizePermission('products.import');

        return (new ProductImportTemplate())->download(app()->getLocale());
    }

    // ── upload + preview ─────────────────────────────────────────────────────

    public function updatedFile(): void
    {
        $this->authorizePermission('products.import');
        $this->result = [];
        $this->forgetFile();
        try {
            $this->validate(['file' => ['required', 'file', 'mimes:xlsx,xls,csv,txt', 'max:' . ProductImportSchema::MAX_KB]]);
        } catch (\Illuminate\Validation\ValidationException) {
            $this->file = null;
            $this->fileError = __('messages.admin.import.file_invalid', ['mb' => ProductImportSchema::MAX_KB / 1024]);

            return;
        }
        $ext = strtolower($this->file->getClientOriginalExtension() ?: 'xlsx');
        $this->storedPath = $this->file->storeAs('imports', Str::uuid() . '.' . $ext, 'local');
        $this->file = null;
        $this->check();
    }

    public function updatedMode(): void
    {
        $this->mode = in_array($this->mode, [ProductImporter::MODE_UPSERT, ProductImporter::MODE_CREATE_ONLY], true) ? $this->mode : ProductImporter::MODE_UPSERT;
        $this->recheck();
    }

    public function updatedDefaultStock(): void
    {
        $this->defaultStock = max(0, min(1000000, (int) $this->defaultStock));
        $this->recheck();
    }

    private function recheck(): void
    {
        if ($this->storedPath !== '') {
            $this->check();
        }
    }

    private function check(): void
    {
        $this->fileError = null;
        $this->summary = [];
        $this->filter = 'all';
        $this->page = 1;
        try {
            $read = (new ProductImporter())->read(Storage::disk('local')->path($this->storedPath));
            $plan = (new ProductImporter())->plan($read['rows'], $this->mode, $this->defaultStock);
        } catch (ImportFileException $e) {
            $this->fileError = $e->getMessage();
            $this->forgetFile();

            return;
        }
        // the full row list lives in the cache (a 2000-row preview would bloat every Livewire request)
        $this->planKey = $this->planKey ?: (string) Str::uuid();
        Cache::put("product-import:{$this->planKey}", array_values(array_map(fn ($r) => [
            'row' => $r['row'], 'action' => $r['action'],
            'brand' => $r['data']['brand'], 'pattern' => $r['data']['pattern'], 'size' => $this->sizeLabel($r['data']),
            'origin' => $r['data']['origin'], 'year' => $r['data']['year'], 'price' => $r['data']['price'],
            'errors' => $r['errors'], 'warnings' => $r['warnings'],
        ], $plan['rows'])), 3600);

        $this->summary = [
            'stats' => $plan['stats'],
            'related' => array_filter($plan['related']),
            'ignored' => $read['ignored'],
        ];
    }

    private function sizeLabel(array $d): string
    {
        return $d['type'] === 'battery' ? trim(($d['battery']['ampere_hour'] ? $d['battery']['ampere_hour'] . 'Ah ' : '') . ($d['battery']['size_code'] ?? '')) : ($d['spec']['width'] ? "{$d['spec']['width']}/{$d['spec']['aspect_ratio']}R{$d['spec']['rim_diameter']}" : '');
    }

    public function setFilter(string $f): void
    {
        $this->filter = in_array($f, ['all', 'create', 'update', 'error'], true) ? $f : 'all';
        $this->page = 1;
    }

    public function gotoPage(int $p): void
    {
        $this->page = max(1, $p);
    }

    // ── import ───────────────────────────────────────────────────────────────

    public function import(): void
    {
        $this->authorizePermission('products.import');
        if ($this->storedPath === '' || ! Storage::disk('local')->exists($this->storedPath)) {
            $this->fileError = __('messages.admin.import.file_unreadable');

            return;
        }
        $importer = new ProductImporter();
        try {
            $read = $importer->read(Storage::disk('local')->path($this->storedPath));
            // re-plan against the current data so the result is exactly what is valid right now
            $plan = $importer->plan($read['rows'], $this->mode, $this->defaultStock);
        } catch (ImportFileException $e) {
            $this->fileError = $e->getMessage();

            return;
        }
        if (($plan['stats']['create'] + $plan['stats']['update']) === 0) {
            $this->fileError = __('messages.admin.import.nothing');

            return;
        }

        \App\Listeners\AuditAdminChanges::$paused = true; // one summary entry below instead of one per row
        try {
            $applied = $importer->apply($plan);
        } finally {
            \App\Listeners\AuditAdminChanges::$paused = false;
        }

        $problems = [];
        foreach ($plan['rows'] as $n => $r) {
            if ($r['action'] === 'error') {
                $problems[] = $this->problemRow($r, $r['errors']);
            } elseif (isset($applied['failed'][$n])) {
                $problems[] = $this->problemRow($r, [$applied['failed'][$n]]);
            }
        }
        $this->errorsKey = '';
        if ($problems) {
            $this->errorsKey = (string) Str::uuid();
            Cache::put("product-import-errors:{$this->errorsKey}", ['admin' => auth('admin')->id(), 'rows' => $problems], 3600);
        }

        AuditLog::create([
            'admin_id' => auth('admin')->id(),
            'action' => 'products.imported',
            'changes' => ['new' => ['created' => $applied['created'], 'updated' => $applied['updated'], 'skipped' => $applied['skipped'] + 0, 'errors' => count($problems), 'new_related' => $applied['new'], 'mode' => $this->mode]],
            'ip' => request()->ip(),
            'user_agent' => request()->userAgent(),
        ]);

        $this->result = [
            'created' => $applied['created'], 'updated' => $applied['updated'],
            'skipped' => $applied['skipped'] + count($problems), 'new' => $applied['new'],
        ];
        Cache::forget("product-import:{$this->planKey}");
        $this->forgetFile();
        $this->summary = [];
    }

    private function problemRow(array $r, array $messages): array
    {
        return ['row' => $r['row'], 'brand' => $r['data']['brand'], 'pattern' => $r['data']['pattern'], 'size' => $this->sizeLabel($r['data']), 'price' => $r['data']['price'], 'problems' => implode(' | ', $messages)];
    }

    public function downloadErrors()
    {
        $this->authorizePermission('products.import');
        $payload = Cache::get("product-import-errors:{$this->errorsKey}");
        abort_unless($payload && $payload['admin'] === auth('admin')->id(), 404);

        $book = new Spreadsheet();
        $sheet = $book->getActiveSheet();
        $head = [__('messages.admin.import.col_row'), ProductImportSchema::label('brand'), ProductImportSchema::label('pattern'), ProductImportSchema::label('size'), ProductImportSchema::label('price'), __('messages.admin.import.col_notes')];
        foreach ($head as $i => $h) {
            $sheet->setCellValue([$i + 1, 1], $h);
        }
        $sheet->getStyle('A1:F1')->getFont()->setBold(true);
        foreach ($payload['rows'] as $r => $row) {
            foreach ([$row['row'], $row['brand'], $row['pattern'], $row['size'], $row['price'], $row['problems']] as $i => $v) {
                // always written as text so a cell starting with "=" can never run as a formula
                $sheet->getCell([$i + 1, $r + 2])->setValueExplicit((string) $v, DataType::TYPE_STRING);
            }
        }
        foreach (['A' => 8, 'B' => 20, 'C' => 20, 'D' => 18, 'E' => 14, 'F' => 90] as $c => $w) {
            $sheet->getColumnDimension($c)->setWidth($w);
        }
        $sheet->setRightToLeft(app()->getLocale() === 'ar');

        return response()->streamDownload(fn () => (new Xlsx($book))->save('php://output'), 'products-import-errors.xlsx');
    }

    public function startOver(): void
    {
        $this->forgetFile();
        $this->summary = [];
        $this->result = [];
        $this->fileError = null;
    }

    private function forgetFile(): void
    {
        if ($this->storedPath !== '') {
            Storage::disk('local')->delete($this->storedPath);
        }
        $this->storedPath = '';
    }

    #[Layout('components.admin.layout', ['title' => 'Import products'])]
    public function render()
    {
        $this->authorizePermission('products.import');
        $rows = $this->planKey && $this->summary ? (Cache::get("product-import:{$this->planKey}") ?? []) : [];
        $filtered = $this->filter === 'all' ? $rows : array_values(array_filter($rows, fn ($r) => $r['action'] === $this->filter || ($this->filter === 'update' && $r['action'] === 'skip')));
        $pages = max(1, (int) ceil(count($filtered) / self::PER_PAGE));
        $this->page = min($this->page, $pages);

        return view('livewire.admin.products.product-import', [
            'pageRows' => array_slice($filtered, ($this->page - 1) * self::PER_PAGE, self::PER_PAGE),
            'pages' => $pages,
            'filteredCount' => count($filtered),
            'maxKb' => ProductImportSchema::MAX_KB,
            'maxRows' => ProductImportSchema::MAX_ROWS,
        ]);
    }
}
