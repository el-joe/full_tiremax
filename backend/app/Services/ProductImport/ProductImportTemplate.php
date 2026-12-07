<?php

namespace App\Services\ProductImport;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\TireSpecOption;
use PhpOffice\PhpSpreadsheet\Cell\DataType;
use PhpOffice\PhpSpreadsheet\Cell\DataValidation;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Style\Alignment;
use PhpOffice\PhpSpreadsheet\Style\Border;
use PhpOffice\PhpSpreadsheet\Style\Fill;
use PhpOffice\PhpSpreadsheet\Cell\Coordinate;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;

/** Builds the downloadable import template: Products (headers + examples), Guide and Lists sheets. */
class ProductImportTemplate
{
    private const REQUIRED = 'FACC15';   // yellow
    private const OPTIONAL = 'E5E7EB';   // gray
    private const CONDITIONAL = 'FDE68A'; // required only for one product type

    public function build(string $locale): Spreadsheet
    {
        $t = fn (string $k, array $r = []) => __("messages.admin.import.$k", $r, $locale);
        $book = new Spreadsheet();
        $rtl = $locale === 'ar';
        $cols = ProductImportSchema::columns();
        $keys = array_keys($cols);

        // ── sheet 1: products ─────────────────────────────────────────
        $sheet = $book->getActiveSheet();
        $sheet->setTitle($t('sheet_products'));
        $sheet->setRightToLeft($rtl);
        foreach ($keys as $i => $key) {
            $col = Coordinate::stringFromColumnIndex($i + 1);
            $required = $cols[$key]['required'];
            $label = ProductImportSchema::label($key, $locale) . ($required === true || $required === 'tire' ? ' *' : '');
            $sheet->setCellValue("{$col}1", $label);
            $fill = $required === true || $required === 'tire' ? self::REQUIRED : ($required === 'battery' ? self::CONDITIONAL : self::OPTIONAL);
            $sheet->getStyle("{$col}1")->applyFromArray([
                'font' => ['bold' => true, 'color' => ['rgb' => '111827']],
                'fill' => ['fillType' => Fill::FILL_SOLID, 'startColor' => ['rgb' => $fill]],
                'alignment' => ['horizontal' => Alignment::HORIZONTAL_CENTER, 'vertical' => Alignment::VERTICAL_CENTER, 'wrapText' => true],
                'borders' => ['allBorders' => ['borderStyle' => Border::BORDER_THIN, 'color' => ['rgb' => '9CA3AF']]],
            ]);
            $sheet->getColumnDimension($col)->setWidth(in_array($key, ['description_ar', 'description_en', 'short_description_ar', 'short_description_en', 'usage_notes_ar', 'usage_notes_en'], true) ? 34 : max(14, mb_strlen($label) + 6));
            // text columns stay text (no 0-stripping of codes); money columns show thousands separators
            if (in_array($key, ['size', 'sku', 'load_index', 'speed_rating', 'size_code'], true)) {
                $sheet->getStyle("{$col}2:{$col}" . (ProductImportSchema::MAX_ROWS + 1))->getNumberFormat()->setFormatCode('@');
            } elseif (in_array($key, ['price', 'sale_price', 'cost'], true)) {
                $sheet->getStyle("{$col}2:{$col}" . (ProductImportSchema::MAX_ROWS + 1))->getNumberFormat()->setFormatCode('#,##0');
            }
            $comment = $sheet->getComment("{$col}1");
            $comment->setWidth('260pt')->setHeight('90pt');
            $comment->getText()->createTextRun(ProductImportSchema::description($key, $locale));
        }
        $sheet->getRowDimension(1)->setRowHeight(34);
        $sheet->freezePane('A2');

        // only the required columns are filled in the examples; optional ones stay empty on purpose
        foreach (ProductImportSchema::exampleRows() as $r => $row) {
            foreach ($row as $key => $value) {
                $col = Coordinate::stringFromColumnIndex(array_search($key, $keys, true) + 1);
                $cell = $sheet->getCell($col . ($r + 2));
                is_string($value) ? $cell->setValueExplicit($value, DataType::TYPE_STRING) : $cell->setValue($value);
            }
        }

        $this->validations($sheet, $keys, $locale, $t);

        // ── sheet 2: guide ────────────────────────────────────────────
        $guide = $book->createSheet();
        $guide->setTitle($t('sheet_guide'));
        $guide->setRightToLeft($rtl);
        $guide->setCellValue('A1', $t('guide_note', ['rows' => ProductImportSchema::MAX_ROWS]));
        $guide->mergeCells('A1:D1');
        $guide->getStyle('A1')->applyFromArray(['font' => ['bold' => true], 'alignment' => ['wrapText' => true, 'vertical' => Alignment::VERTICAL_CENTER]]);
        $guide->getRowDimension(1)->setRowHeight(44);
        foreach ([$t('guide_column'), $t('guide_required'), $t('guide_description'), $t('guide_example')] as $i => $h) {
            $guide->setCellValue(Coordinate::stringFromColumnIndex($i + 1) . '3', $h);
        }
        $guide->getStyle('A3:D3')->applyFromArray(['font' => ['bold' => true], 'fill' => ['fillType' => Fill::FILL_SOLID, 'startColor' => ['rgb' => self::OPTIONAL]]]);
        $example = ProductImportSchema::exampleRows()[0];
        $row = 4;
        foreach ($cols as $key => $def) {
            $req = $def['required'];
            $guide->setCellValue("A{$row}", ProductImportSchema::label($key, $locale));
            $guide->setCellValue("B{$row}", $req === true ? $t('req_yes') : ($req === 'tire' ? $t('req_tire') : ($req === 'battery' ? $t('req_battery') : $t('req_no'))));
            $guide->setCellValue("C{$row}", ProductImportSchema::description($key, $locale));
            $guide->getCell("D{$row}")->setValueExplicit((string) ($example[$key] ?? ''), DataType::TYPE_STRING);
            $guide->getStyle("A{$row}:B{$row}")->getFill()->setFillType(Fill::FILL_SOLID)->getStartColor()->setRGB($req === true || $req === 'tire' ? self::REQUIRED : ($req === 'battery' ? self::CONDITIONAL : 'FFFFFF'));
            $row++;
        }
        foreach (['A' => 26, 'B' => 20, 'C' => 90, 'D' => 18] as $c => $w) {
            $guide->getColumnDimension($c)->setWidth($w);
        }
        $guide->getStyle("C4:C{$row}")->getAlignment()->setWrapText(true);

        // ── sheet 3: lists ────────────────────────────────────────────
        $lists = $book->createSheet();
        $lists->setTitle($t('sheet_lists'));
        $lists->setRightToLeft($rtl);
        $blocks = [
            [__('messages.admin.brands', [], $locale), Brand::with('translations')->orderBy('sort_order')->get()->map(fn ($b) => $b->translate($locale)?->name ?: $b->name)->all()],
            [__('messages.admin.categories', [], $locale), Category::with('translations')->orderBy('sort_order')->get()->map(fn ($c) => $c->translate($locale)?->name ?: $c->name)->all()],
            [__('messages.admin.tire_specs.fields.width', [], $locale), array_keys(TireSpecOption::choices('width'))],
            [__('messages.admin.tire_specs.fields.aspect_ratio', [], $locale), array_keys(TireSpecOption::choices('aspect_ratio'))],
            [__('messages.admin.tire_specs.fields.rim_diameter', [], $locale), array_keys(TireSpecOption::choices('rim_diameter'))],
            [__('messages.admin.tire_specs.fields.load_index', [], $locale), array_keys(TireSpecOption::choices('load_index'))],
            [__('messages.admin.tire_specs.fields.speed_rating', [], $locale), array_keys(TireSpecOption::choices('speed_rating'))],
            [ProductImportSchema::label('type', $locale), ProductImportSchema::types()],
            [ProductImportSchema::label('usage_type', $locale), self::usageKeys()],
            [ProductImportSchema::label('badges', $locale), self::badgeKeys()],
        ];
        $lists->setCellValue('A1', $t('lists_title'));
        $lists->getStyle('A1')->getFont()->setBold(true);
        foreach ($blocks as $i => [$title, $values]) {
            $col = Coordinate::stringFromColumnIndex($i + 1);
            $lists->setCellValue("{$col}3", $title);
            $lists->getStyle("{$col}3")->applyFromArray(['font' => ['bold' => true], 'fill' => ['fillType' => Fill::FILL_SOLID, 'startColor' => ['rgb' => self::OPTIONAL]]]);
            foreach (array_values($values) as $j => $v) {
                $lists->getCell($col . ($j + 4))->setValueExplicit((string) $v, DataType::TYPE_STRING);
            }
            $lists->getColumnDimension($col)->setWidth(22);
        }

        $book->setActiveSheetIndex(0);

        return $book;
    }

    public function download(string $locale): \Symfony\Component\HttpFoundation\StreamedResponse
    {
        $book = $this->build($locale);

        return response()->streamDownload(function () use ($book) {
            (new Xlsx($book))->save('php://output');
        }, 'products-import-template.xlsx', ['Content-Type' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet']);
    }

    public static function usageKeys(): array
    {
        return ['summer', 'winter', 'all_season', 'off_road'];
    }

    public static function badgeKeys(): array
    {
        return [Product::BADGE_BEST_SELLER, Product::BADGE_BEST_CHOICE, Product::BADGE_SPECIAL_OFFER, Product::BADGE_NEW];
    }

    /** Dropdowns / number rules on the products sheet (warn-only so a pasted value is never silently blocked). */
    private function validations($sheet, array $keys, string $locale, callable $t): void
    {
        $last = ProductImportSchema::MAX_ROWS + 1;
        $list = function (string $key, array $values) use ($sheet, $keys, $last) {
            $col = Coordinate::stringFromColumnIndex(array_search($key, $keys, true) + 1);
            $dv = new DataValidation();
            $dv->setType(DataValidation::TYPE_LIST)->setErrorStyle(DataValidation::STYLE_WARNING)->setAllowBlank(true)
                ->setShowDropDown(false)->setShowErrorMessage(true)->setFormula1('"' . implode(',', $values) . '"');
            $sheet->setDataValidation("{$col}2:{$col}{$last}", $dv);
        };
        $number = function (string $key, string $type, $min, $max = null) use ($sheet, $keys, $last) {
            $col = Coordinate::stringFromColumnIndex(array_search($key, $keys, true) + 1);
            $dv = new DataValidation();
            $dv->setType($type)->setErrorStyle(DataValidation::STYLE_WARNING)->setAllowBlank(true)->setShowErrorMessage(true)
                ->setOperator($max === null ? DataValidation::OPERATOR_GREATERTHANOREQUAL : DataValidation::OPERATOR_BETWEEN)->setFormula1((string) $min);
            if ($max !== null) {
                $dv->setFormula2((string) $max);
            }
            $sheet->setDataValidation("{$col}2:{$col}{$last}", $dv);
        };
        $list('type', ProductImportSchema::types());
        $list('usage_type', self::usageKeys());
        $yesNo = [$t('yes'), $t('no')];
        foreach (['runflat', 'is_featured', 'is_active'] as $k) {
            $list($k, $yesNo);
        }
        $number('year', DataValidation::TYPE_WHOLE, 1990, (int) date('Y') + 1);
        $number('price', DataValidation::TYPE_DECIMAL, 0);
        $number('expert_rating', DataValidation::TYPE_DECIMAL, 0, 5);
    }
}
