<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Versioned purpose, recipient, data scope and expiry; revocation is explicit and audited. */
class TenantConsent extends RentWealthModel
{
    protected $table = 'tenant_consents';

    protected function casts(): array
    {
        return [
            'data_scope' => 'array',
            'granted_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function tenantIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'tenant_identity_id', 'id');
    }

    public function grantedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'granted_by_user_id', 'id');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function reportRecipient(): BelongsTo
    {
        return $this->belongsTo(ReportRecipient::class, 'report_recipient_id', 'id');
    }

    public function reportShareGrants(): HasMany
    {
        return $this->hasMany(ReportShareGrant::class, 'tenant_consent_id', 'id');
    }

    public function documentAccessGrants(): HasMany
    {
        return $this->hasMany(DocumentAccessGrant::class, 'tenant_consent_id', 'id');
    }
}
