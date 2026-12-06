<?php

namespace App\Support;

class TireSize
{
    /** Parses "205/55R16", "205 55 16", "205-55-16" → [width, aspect_ratio, rim_diameter] or null. */
    public static function parse(?string $s): ?array
    {
        if ($s && preg_match('/(\d{3})\s*[\/\-\s]\s*(\d{2})\s*[a-zA-Z\/\-\s]*\s*(\d{2})/', $s, $m)) {
            [$w, $a, $r] = [(int) $m[1], (int) $m[2], (int) $m[3]];
            // plausible passenger/SUV/truck ranges; rejects garbage like 999/99R99
            return ($w >= 125 && $w <= 395 && $a >= 20 && $a <= 95 && $r >= 10 && $r <= 30) ? ['width' => $w, 'aspect_ratio' => $a, 'rim_diameter' => $r] : null;
        }

        return null;
    }

    /** Splits free text ("205/55R16, 225/45R17") into parsed sizes. */
    public static function parseMany(?string $text): array
    {
        return collect(preg_split('/[,\n;،]+/', (string) $text))
            ->map(fn ($p) => self::parse(trim($p)))->filter()->unique(fn ($s) => implode('-', $s))->values()->all();
    }
}
