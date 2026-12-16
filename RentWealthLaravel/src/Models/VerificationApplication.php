<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Draft applicant case. Identity approval and property authority are separate applications; no automatic portfolio approval. */
class VerificationApplication extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'verification_applications';

    protected $attributes = [
        'status' => 'draft',
    ];

    protected function casts(): array
    {
        return [
            'submitted_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function applicantUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'applicant_user_id', 'id');
    }

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function managementAgreement(): BelongsTo
    {
        return $this->belongsTo(ManagementAgreement::class, 'management_agreement_id', 'id');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function currentRevision(): BelongsTo
    {
        return $this->belongsTo(VerificationEvidenceRevision::class, 'current_revision_id', 'id');
    }

    public function assignedReviewerAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'assigned_reviewer_admin_id', 'id');
    }

    public function verificationEvidenceRevisions(): HasMany
    {
        return $this->hasMany(VerificationEvidenceRevision::class, 'verification_application_id', 'id');
    }

    public function verificationEvidenceDocuments(): HasMany
    {
        return $this->hasMany(VerificationEvidenceDocument::class, 'verification_application_id', 'id');
    }

    public function verificationChecks(): HasMany
    {
        return $this->hasMany(VerificationCheck::class, 'verification_application_id', 'id');
    }

    public function verificationDecisions(): HasMany
    {
        return $this->hasMany(VerificationDecision::class, 'verification_application_id', 'id');
    }

    public function verificationApplicationEvents(): HasMany
    {
        return $this->hasMany(VerificationApplicationEvent::class, 'verification_application_id', 'id');
    }

    public function collectionBlocks(): HasMany
    {
        return $this->hasMany(CollectionBlock::class, 'source_verification_application_id', 'id');
    }

    public function documentAccessGrants(): HasMany
    {
        return $this->hasMany(DocumentAccessGrant::class, 'verification_application_id', 'id');
    }
}
