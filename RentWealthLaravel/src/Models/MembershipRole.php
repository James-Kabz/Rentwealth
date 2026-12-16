<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Multiple workspace roles per membership. */
class MembershipRole extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'membership_roles';

    protected $attributes = [
        'access_scope' => 'assigned_properties',
    ];

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'starts_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function membership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'membership_id', 'id');
    }

    public function organizationRole(): BelongsTo
    {
        return $this->belongsTo(OrganizationRole::class, 'organization_role_id', 'id');
    }

    public function propertyOwner(): BelongsTo
    {
        return $this->belongsTo(PropertyOwner::class, 'property_owner_id', 'id');
    }

    public function grantedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'granted_by_membership_id', 'id');
    }

    public function propertyAccessGrants(): HasMany
    {
        return $this->hasMany(PropertyAccessGrant::class, 'membership_role_id', 'id');
    }
}
