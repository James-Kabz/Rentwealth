<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Hashed single report access token, consent-bound recipient, expiry and revocation. */
class ReportShareGrant extends RentWealthModel
{
    protected $table = 'report_share_grants';

    protected $hidden = ['token_hash'];

    protected function casts(): array
    {
        return [
            'expires_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function creditReport(): BelongsTo
    {
        return $this->belongsTo(CreditReport::class, 'credit_report_id', 'id');
    }

    public function tenantConsent(): BelongsTo
    {
        return $this->belongsTo(TenantConsent::class, 'tenant_consent_id', 'id');
    }

    public function createdByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by_user_id', 'id');
    }

    public function reportRecipient(): BelongsTo
    {
        return $this->belongsTo(ReportRecipient::class, 'report_recipient_id', 'id');
    }

    public function reportAccessLogs(): HasMany
    {
        return $this->hasMany(ReportAccessLog::class, 'report_share_grant_id', 'id');
    }
}
