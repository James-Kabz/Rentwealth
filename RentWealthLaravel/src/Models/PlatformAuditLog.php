<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Append-only platform audit envelope; subject IDs are audit references, not ownership. */
class PlatformAuditLog extends RentWealthModel
{
    use AppendOnly;

    protected $table = 'platform_audit_logs';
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

    public function platformAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'platform_admin_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function supportAccessSession(): BelongsTo
    {
        return $this->belongsTo(SupportAccessSession::class, 'support_access_session_id', 'id');
    }
}
