<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Append-only redacted activity envelope; entity IDs may refer to archived subjects. */
class OrganizationAuditLog extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'organization_audit_logs';
    public const UPDATED_AT = null;

    protected $attributes = [
        'redacted_context' => '{}',
    ];

    protected function casts(): array
    {
        return [
            'redacted_context' => 'array',
            'occurred_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function actorUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_user_id', 'id');
    }

    public function supportAccessSession(): BelongsTo
    {
        return $this->belongsTo(SupportAccessSession::class, 'support_access_session_id', 'id');
    }
}
