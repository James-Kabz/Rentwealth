<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable, reasoned decisions for one revision. Approval expiry and later revocation are explicit. */
class VerificationDecision extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'verification_decisions';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'decided_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function verificationApplication(): BelongsTo
    {
        return $this->belongsTo(VerificationApplication::class, 'verification_application_id', 'id');
    }

    public function revision(): BelongsTo
    {
        return $this->belongsTo(VerificationEvidenceRevision::class, 'revision_id', 'id');
    }

    public function reviewerAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'reviewer_admin_id', 'id');
    }
}
