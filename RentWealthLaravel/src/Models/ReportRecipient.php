<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Tenant-selected external report recipients; no lender account, products or underwriting records. */
class ReportRecipient extends RentWealthModel
{
    protected $table = 'report_recipients';

    protected $hidden = ['contact_ciphertext'];

    protected function casts(): array
    {
        return [
            'verified_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function tenantConsents(): HasMany
    {
        return $this->hasMany(TenantConsent::class, 'report_recipient_id', 'id');
    }

    public function reportShareGrants(): HasMany
    {
        return $this->hasMany(ReportShareGrant::class, 'report_recipient_id', 'id');
    }

    public function reportAccessLogs(): HasMany
    {
        return $this->hasMany(ReportAccessLog::class, 'report_recipient_id', 'id');
    }

    public function documentAccessGrants(): HasMany
    {
        return $this->hasMany(DocumentAccessGrant::class, 'report_recipient_id', 'id');
    }

    public function tenantIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'tenant_identity_id', 'id');
    }

    public function verifiedUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'verified_user_id', 'id');
    }
}
