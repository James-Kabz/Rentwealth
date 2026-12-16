<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Many platform roles per administrator. */
class PlatformAdminRoleAssignment extends RentWealthModel
{
    protected $table = 'platform_admin_role_assignments';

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

    public function platformAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'platform_admin_id', 'id');
    }

    public function platformRole(): BelongsTo
    {
        return $this->belongsTo(PlatformRole::class, 'platform_role_id', 'id');
    }
}
