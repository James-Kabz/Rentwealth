<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Append-only application state transitions, actors and evidence versions, inserted by database transition guard. */
class VerificationApplicationEvent extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'verification_application_events';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'occurred_at' => 'immutable_datetime',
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

    public function actorUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_user_id', 'id');
    }
}
