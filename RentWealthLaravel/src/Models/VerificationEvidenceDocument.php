<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Private document links bound to an immutable evidence revision and declared evidence purpose. */
class VerificationEvidenceDocument extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'verification_evidence_documents';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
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

    public function document(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'document_id', 'id');
    }
}
