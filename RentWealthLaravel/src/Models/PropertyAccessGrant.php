<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Membership access narrowed to named properties and capability. */
class PropertyAccessGrant extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'property_access_grants';

    protected function casts(): array
    {
        return [
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'starts_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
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

    public function grantedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'granted_by_membership_id', 'id');
    }

    public function membershipRole(): BelongsTo
    {
        return $this->belongsTo(MembershipRole::class, 'membership_role_id', 'id');
    }
}
