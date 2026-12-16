<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Reviewable account closure; financial/legal holds prevent indiscriminate deletion. */
class OrganizationDeletionRequest extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'organization_deletion_requests';

    protected function casts(): array
    {
        return [
            'retention_until' => 'immutable_date',
            'completed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function requestedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'requested_by_membership_id', 'id');
    }

    public function reviewedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'reviewed_by_admin_id', 'id');
    }
}
