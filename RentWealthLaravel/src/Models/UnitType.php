<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Configurable studios, 1BR, 2BR, commercial and other setups. */
class UnitType extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'unit_types';

    protected function casts(): array
    {
        return [
            'bedrooms' => 'integer',
            'bathrooms' => 'decimal:1',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function units(): HasMany
    {
        return $this->hasMany(Unit::class, 'unit_type_id', 'id');
    }
}
