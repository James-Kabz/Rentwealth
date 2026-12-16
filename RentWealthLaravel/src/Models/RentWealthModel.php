<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

abstract class RentWealthModel extends Model
{
    use HasUuids;

    public $incrementing = false;
    protected $keyType = 'string';
    // Commands/services assign validated fields explicitly. Do not fill request payloads.
    protected $guarded = ['*'];
    protected $dateFormat = 'Y-m-d H:i:s.uP';
}
