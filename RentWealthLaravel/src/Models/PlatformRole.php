<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** Internal platform role definitions. */
class PlatformRole extends RentWealthModel
{
    protected $table = 'platform_roles';

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function platformAdminRoleAssignments(): HasMany
    {
        return $this->hasMany(PlatformAdminRoleAssignment::class, 'platform_role_id', 'id');
    }

    public function platformRolePermissions(): HasMany
    {
        return $this->hasMany(PlatformRolePermission::class, 'platform_role_id', 'id');
    }
}
