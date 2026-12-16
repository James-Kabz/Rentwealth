<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Independent reviewer checks with provenance. Uploaded deeds alone do not establish authority. */
class VerificationCheck extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'verification_checks';
    public const UPDATED_AT = null;

    protected $hidden = ['source_reference_ciphertext'];

    protected function casts(): array
    {
        return [
            'performed_at' => 'immutable_datetime',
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

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function performedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'performed_by_admin_id', 'id');
    }
}
