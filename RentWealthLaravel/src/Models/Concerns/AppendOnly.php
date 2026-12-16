<?php

declare(strict_types=1);

namespace RentWealth\Models\Concerns;

use LogicException;

trait AppendOnly
{
    public static function bootAppendOnly(): void
    {
        static::updating(fn () => throw new LogicException('Append-only records cannot be updated. Create a correcting event.'));
        static::deleting(fn () => throw new LogicException('Append-only records cannot be deleted.'));
    }
}
