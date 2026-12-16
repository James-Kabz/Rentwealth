<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** Named permission catalog shared by role definitions. */
class Permission extends RentWealthModel
{
    protected $table = 'permissions';

    protected $attributes = [
        'domain' => 'workspace',
    ];

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function platformRolePermissions(): HasMany
    {
        return $this->hasMany(PlatformRolePermission::class, 'permission_id', 'id');
    }

    public function rolePermissions(): HasMany
    {
        return $this->hasMany(RolePermission::class, 'permission_id', 'id');
    }
}
