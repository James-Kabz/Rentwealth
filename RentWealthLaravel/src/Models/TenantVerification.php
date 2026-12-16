<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Private country-specific identity verification and expiry; no raw national ID fields. */
class TenantVerification extends RentWealthModel
{
    protected $table = 'tenant_verifications';

    protected function casts(): array
    {
        return [
            'verified_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function tenantIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'tenant_identity_id', 'id');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function reviewedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'reviewed_by_admin_id', 'id');
    }
}
