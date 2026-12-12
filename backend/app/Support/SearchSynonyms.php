<?php

namespace App\Support;

class SearchSynonyms
{
    private const TYPES = [
        'battery' => ['بطارية', 'بطاريه', 'بطاريات', 'battery', 'batteries', 'باتري'],
        'tire' => ['اطار', 'إطار', 'اطارات', 'إطارات', 'تاير', 'تايرات', 'tire', 'tires', 'tyre', 'tyres'],
    ];

    /** A bare category word ("بطاريات", "tyres") means "show that type", not a name match. */
    public static function type(string $term): ?string
    {
        $t = mb_strtolower(trim($term));
        foreach (self::TYPES as $type => $words) {
            if (in_array($t, $words, true)) {
                return $type;
            }
        }
        return null;
    }
}
