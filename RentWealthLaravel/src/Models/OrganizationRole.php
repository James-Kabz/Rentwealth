<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Workspace role definitions: owner, manager, finance, caretaker and owner viewer. */
class OrganizationRole extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'organization_roles';

    protected $attributes = [
        'is_system_template' => false,
    ];

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'is_system_template' => 'boolean',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function rolePermissions(): HasMany
    {
        return $this->hasMany(RolePermission::class, 'organization_role_id', 'id');
    }

    public function membershipRoles(): HasMany
    {
        return $this->hasMany(MembershipRole::class, 'organization_role_id', 'id');
    }

    public function organizationInvitations(): HasMany
    {
        return $this->hasMany(OrganizationInvitation::class, 'organization_role_id', 'id');
    }
}
