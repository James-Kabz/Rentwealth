<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Effective-dated advertised rent; accepted lease terms remain immutable snapshots. */
class UnitRate extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'unit_rates';

    protected function casts(): array
    {
        return [
            'rent_minor' => 'integer',
            'deposit_required_minor' => 'integer',
            'valid_from' => 'immutable_date',
            'valid_until' => 'immutable_date',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function unit(): BelongsTo
    {
        return $this->belongsTo(Unit::class, 'unit_id', 'id');
    }
}
