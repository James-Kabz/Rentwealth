<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Physical inventory; occupancy derives from dated assignments and reservations. */
class Unit extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'units';

    protected $attributes = [
        'physical_status' => 'ready',
    ];

    protected function casts(): array
    {
        return [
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

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function unitType(): BelongsTo
    {
        return $this->belongsTo(UnitType::class, 'unit_type_id', 'id');
    }

    public function unitRates(): HasMany
    {
        return $this->hasMany(UnitRate::class, 'unit_id', 'id');
    }

    public function unitAssignments(): HasMany
    {
        return $this->hasMany(UnitAssignment::class, 'unit_id', 'id');
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'target_unit_id', 'id');
    }
}
