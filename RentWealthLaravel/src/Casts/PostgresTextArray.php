<?php

declare(strict_types=1);

namespace RentWealth\Casts;

use Illuminate\Contracts\Database\Eloquent\CastsAttributes;
use InvalidArgumentException;

/** One-dimensional native PostgreSQL text[]; quotes, escapes and NULL are preserved. */
final class PostgresTextArray implements CastsAttributes
{
    public function get($model, string $key, $value, array $attributes): ?array
    {
        if ($value === null) {
            return null;
        }
        if ($value === '{}') {
            return [];
        }
        if (! is_string($value) || $value[0] !== '{' || substr($value, -1) !== '}') {
            throw new InvalidArgumentException('Expected a one-dimensional PostgreSQL text array.');
        }
        $body = substr($value, 1, -1);
        $items = []; $token = ''; $quoted = false; $wasQuoted = false; $escaped = false;
        for ($i = 0; $i < strlen($body); $i++) {
            $char = $body[$i];
            if ($escaped) { $token .= $char; $escaped = false; continue; }
            if ($char === '\\') { $escaped = true; continue; }
            if ($char === '"') { $quoted = ! $quoted; $wasQuoted = true; continue; }
            if (! $quoted && ($char === '{' || $char === '}')) {
                throw new InvalidArgumentException('Multidimensional arrays are not supported.');
            }
            if ($char === ',' && ! $quoted) {
                $items[] = ! $wasQuoted && strtoupper($token) === 'NULL' ? null : $token;
                $token = ''; $wasQuoted = false;
            } else { $token .= $char; }
        }
        if ($quoted || $escaped) { throw new InvalidArgumentException('Malformed PostgreSQL text array.'); }
        $items[] = ! $wasQuoted && strtoupper($token) === 'NULL' ? null : $token;
        return $items;
    }

    public function set($model, string $key, $value, array $attributes): ?string
    {
        if ($value === null) { return null; }
        if (! is_array($value) || ! array_is_list($value)) {
            throw new InvalidArgumentException('Expected a list of strings or null.');
        }
        return '{'.implode(',', array_map(function ($item): string {
            if ($item === null) { return 'NULL'; }
            if (! is_string($item) || str_contains($item, "\0")) {
                throw new InvalidArgumentException('PostgreSQL text arrays accept strings or null.');
            }
            return '"'.str_replace(['\\', '"'], ['\\\\', '\\"'], $item).'"';
        }, $value)).'}';
    }
}
