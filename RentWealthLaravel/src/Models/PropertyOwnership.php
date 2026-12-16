<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Effective-dated ownership shares; total may not exceed 100%. */
class PropertyOwnership extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'property_ownerships';

    protected function casts(): array
    {
        return [
            'share_basis_points' => 'integer',
            'starts_on' => 'immutable_date',
            'ends_on' => 'immutable_date',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function propertyOwner(): BelongsTo
    {
        return $this->belongsTo(PropertyOwner::class, 'property_owner_id', 'id');
    }
}
