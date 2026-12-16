<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Immutable submitted evidence version. New information creates a new revision; source documents are never replaced. */
class VerificationEvidenceRevision extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'verification_evidence_revisions';
    public const UPDATED_AT = null;

    protected $hidden = ['property_reference_ciphertext'];

    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'submitted_at' => 'immutable_datetime',
            'applicant_snapshot' => 'array',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'current_revision_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function verificationApplication(): BelongsTo
    {
        return $this->belongsTo(VerificationApplication::class, 'verification_application_id', 'id');
    }

    public function submittedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'submitted_by_user_id', 'id');
    }

    public function verificationEvidenceDocuments(): HasMany
    {
        return $this->hasMany(VerificationEvidenceDocument::class, 'revision_id', 'id');
    }

    public function verificationChecks(): HasMany
    {
        return $this->hasMany(VerificationCheck::class, 'revision_id', 'id');
    }

    public function verificationDecisions(): HasMany
    {
        return $this->hasMany(VerificationDecision::class, 'revision_id', 'id');
    }

    public function verificationApplicationEvents(): HasMany
    {
        return $this->hasMany(VerificationApplicationEvent::class, 'revision_id', 'id');
    }
}
