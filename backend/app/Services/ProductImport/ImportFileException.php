<?php

namespace App\Services\ProductImport;

/** The uploaded file cannot be used at all (unreadable, empty, missing required columns…). Message is already translated. */
class ImportFileException extends \RuntimeException
{
}
