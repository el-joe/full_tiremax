<?php

namespace App\Services;

use App\Models\Fitment;
use App\Models\Product;
use App\Models\VehicleModel;
use App\Services\ProductImport\ImportFileException;
use Illuminate\Support\Facades\DB;
use PhpOffice\PhpSpreadsheet\IOFactory;
use PhpOffice\PhpSpreadsheet\Spreadsheet;

/**
 * Vehicle ↔ product fitment rows from Excel/CSV. plan() writes nothing; apply() writes what plan() accepted.
 * Columns (Arabic or English headers): make, model, year_from, year_to, sku, type.
 */
class FitmentImporter
{
    public const MAX_ROWS = 5000;

    private const HEADERS = [
        'make' => ['make', 'الشركة', 'الشركة المصنعة', 'الماركة'],
        'model' => ['model', 'الموديل'],
        'year_from' => ['year from', 'year_from', 'from', 'من سنة'],
        'year_to' => ['year to', 'year_to', 'to', 'إلى سنة', 'الى سنة'],
        'sku' => ['sku', 'رمز المنتج', 'كود المنتج'],
        'type' => ['type', 'النوع', 'نوع التوافق'],
    ];

    private const TYPES = [
        'fit' => ['', 'fit', 'compatible', 'متوافق'],
        'is_oem' => ['oem', 'original', 'أصلي', 'اصلي'],
        'is_alternative' => ['alternative', 'alt', 'بديل'],
        'is_excluded' => ['excluded', 'not compatible', 'مستثنى', 'غير متوافق'],
    ];

    /** @return array{rows: array<int, array>, errors: array<int, string>} both keyed by Excel row number */
    public function plan(string $path): array
    {
        try {
            $reader = IOFactory::createReaderForFile($path);
            $reader->setReadDataOnly(true);
            $data = $reader->load($path)->getSheet(0)->toArray(null, false, false, false);
        } catch (\Throwable) {
            throw new ImportFileException(__('messages.admin.import.file_unreadable'));
        }

        $norm = fn ($v) => mb_strtolower(trim((string) $v, " \t\n\r\0\x0B*"));
        $columns = [];
        foreach (array_shift($data) ?? [] as $i => $cell) {
            foreach (self::HEADERS as $key => $names) {
                if (in_array($norm($cell), $names, true)) {
                    $columns[$key] ??= $i;
                }
            }
        }
        if ($missing = array_diff(['make', 'model', 'sku'], array_keys($columns))) {
            throw new ImportFileException(__('messages.admin.import.missing_columns', ['cols' => implode('، ', $missing)]));
        }
        if (count($data) > self::MAX_ROWS) {
            throw new ImportFileException(__('messages.admin.import.too_many_rows', ['rows' => self::MAX_ROWS]));
        }

        $skus = Product::pluck('id', 'sku')->mapWithKeys(fn ($id, $sku) => [$norm($sku) => $id]);
        $vehicles = []; // "make|model" in either language => vehicles
        foreach (VehicleModel::with(['translations', 'make.translations', 'vehicles'])->get() as $model) {
            foreach ($model->make?->translations ?? [] as $make) {
                foreach ($model->translations as $name) {
                    $vehicles[$norm($make->name) . '|' . $norm($name->name)] = $model->vehicles;
                }
            }
        }

        $rows = $errors = [];
        foreach ($data as $i => $cells) {
            if (!array_filter($cells, fn ($c) => trim((string) $c) !== '')) {
                continue;
            }
            $n = $i + 2;
            $cell = fn (string $k) => isset($columns[$k]) ? $cells[$columns[$k]] ?? null : null;
            $product = $skus[$norm($cell('sku'))] ?? null;
            $type = collect(self::TYPES)->search(fn ($names) => in_array($norm($cell('type')), $names, true));
            $from = $this->year($cell('year_from'));
            $to = $this->year($cell('year_to'));
            $matches = collect($vehicles[$norm($cell('make')) . '|' . $norm($cell('model'))] ?? [])
                ->filter(fn ($v) => (!$from || !$v->year_to || $v->year_to >= $from) && (!$to || !$v->year_from || $v->year_from <= $to));

            $error = match (true) {
                !$product => __('messages.admin.fitment_import.no_product', ['sku' => $cell('sku')]),
                $from === false || $to === false || ($from && $to && $from > $to) => __('messages.admin.fitment_import.bad_years'),
                $type === false => __('messages.admin.fitment_import.bad_type', ['type' => $cell('type')]),
                $matches->isEmpty() => __('messages.admin.fitment_import.no_vehicle', ['vehicle' => trim($cell('make') . ' ' . $cell('model') . " $from")]),
                default => null,
            };
            if ($error) {
                $errors[$n] = $error;
                continue;
            }
            foreach ($matches as $v) {
                $rows[] = ['vehicle_id' => $v->id, 'product_id' => $product, 'year_from' => $from, 'year_to' => $to,
                    'is_oem' => $type === 'is_oem', 'is_alternative' => $type === 'is_alternative', 'is_excluded' => $type === 'is_excluded'];
            }
        }

        return ['rows' => $rows, 'errors' => $errors];
    }

    /** @return array{created: int, updated: int} */
    public function apply(array $rows): array
    {
        return DB::transaction(function () use ($rows) {
            $done = ['created' => 0, 'updated' => 0];
            foreach ($rows as $row) {
                $f = Fitment::updateOrCreate(array_intersect_key($row, array_flip(['vehicle_id', 'product_id'])), $row);
                $done[$f->wasRecentlyCreated ? 'created' : 'updated']++;
            }

            return $done;
        });
    }

    public function template(): Spreadsheet
    {
        $book = new Spreadsheet();
        $sheet = $book->getActiveSheet();
        $ar = app()->getLocale() === 'ar';
        $sheet->setRightToLeft($ar);
        $sheet->fromArray([
            $ar ? ['الشركة *', 'الموديل *', 'من سنة', 'إلى سنة', 'SKU *', 'النوع'] : ['Make *', 'Model *', 'Year from', 'Year to', 'SKU *', 'Type'],
            ['Toyota', 'Camry', 2018, 2024, Product::value('sku') ?? 'SKU-1', $ar ? 'متوافق' : 'fit'],
        ]);
        $sheet->getStyle('A1:F1')->getFont()->setBold(true);
        foreach (range('A', 'F') as $c) {
            $sheet->getColumnDimension($c)->setWidth(20);
        }

        return $book;
    }

    /** null when empty, false when not a year */
    private function year(mixed $v): int|false|null
    {
        $v = trim((string) $v);

        return $v === '' ? null : filter_var($v, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1950, 'max_range' => 2100]]);
    }
}
