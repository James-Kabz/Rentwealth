<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Private evidence disclosure grants; a file FK alone never authorizes reading its bytes. */
class DocumentAccessGrant extends RentWealthModel
{
    protected $table = 'document_access_grants';

    protected function casts(): array
    {
        return [
            'expires_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function document(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'document_id', 'id');
    }

    public function granteeUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'grantee_user_id', 'id');
    }

    public function tenantConsent(): BelongsTo
    {
        return $this->belongsTo(TenantConsent::class, 'tenant_consent_id', 'id');
    }

    public function reportRecipient(): BelongsTo
    {
        return $this->belongsTo(ReportRecipient::class, 'report_recipient_id', 'id');
    }

    public function verificationApplication(): BelongsTo
    {
        return $this->belongsTo(VerificationApplication::class, 'verification_application_id', 'id');
    }
}
