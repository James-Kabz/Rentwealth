<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Actual owners represented by an agency; portal membership can be read-only. */
class PropertyOwner extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'property_owners';

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function membershipRoles(): HasMany
    {
        return $this->hasMany(MembershipRole::class, 'property_owner_id', 'id');
    }

    public function organizationInvitations(): HasMany
    {
        return $this->hasMany(OrganizationInvitation::class, 'property_owner_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function contactDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'contact_document_id', 'id');
    }

    public function propertyOwnerships(): HasMany
    {
        return $this->hasMany(PropertyOwnership::class, 'property_owner_id', 'id');
    }

    public function propertyPayoutRoutes(): HasMany
    {
        return $this->hasMany(PropertyPayoutRoute::class, 'property_owner_id', 'id');
    }

    public function propertyOwnerMemberships(): HasMany
    {
        return $this->hasMany(PropertyOwnerMembership::class, 'property_owner_id', 'id');
    }

    public function managementAgreements(): HasMany
    {
        return $this->hasMany(ManagementAgreement::class, 'property_owner_id', 'id');
    }
}
