<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Verified owner representatives within an agency workspace; ownership alone is not login permission. */
class PropertyOwnerMembership extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'property_owner_memberships';

    protected function casts(): array
    {
        return [
            'starts_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function propertyOwner(): BelongsTo
    {
        return $this->belongsTo(PropertyOwner::class, 'property_owner_id', 'id');
    }

    public function membership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'membership_id', 'id');
    }

    public function verifiedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'verified_by_membership_id', 'id');
    }
}
