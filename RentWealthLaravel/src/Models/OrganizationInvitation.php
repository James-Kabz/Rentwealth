<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Staff invitations with hashed, expiring, single-use tokens. */
class OrganizationInvitation extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'organization_invitations';

    protected $hidden = ['token_hash'];

    protected $attributes = [
        'access_scope' => 'assigned_properties',
    ];

    protected function casts(): array
    {
        return [
            'expires_at' => 'immutable_datetime',
            'accepted_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function organizationRole(): BelongsTo
    {
        return $this->belongsTo(OrganizationRole::class, 'organization_role_id', 'id');
    }

    public function invitedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'invited_by_membership_id', 'id');
    }

    public function acceptedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'accepted_by_user_id', 'id');
    }

    public function propertyOwner(): BelongsTo
    {
        return $this->belongsTo(PropertyOwner::class, 'property_owner_id', 'id');
    }

    public function organizationInvitationProperties(): HasMany
    {
        return $this->hasMany(OrganizationInvitationProperty::class, 'organization_invitation_id', 'id');
    }
}
