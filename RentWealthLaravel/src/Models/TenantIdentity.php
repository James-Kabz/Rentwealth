<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Permanent, private tenant identity. Moving never replaces this ID. */
class TenantIdentity extends RentWealthModel
{
    protected $table = 'tenant_identities';

    protected $hidden = ['legal_name_ciphertext', 'identity_fingerprint_hash'];

    protected $attributes = [
        'verification_status' => 'unverified',
    ];

    protected function casts(): array
    {
        return [
            'merged_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'id');
    }

    public function residencyCountry(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'residency_country_code', 'code');
    }

    public function mergedIntoIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'merged_into_identity_id', 'id');
    }

    public function tenantIdentities(): HasMany
    {
        return $this->hasMany(TenantIdentity::class, 'merged_into_identity_id', 'id');
    }

    public function documents(): HasMany
    {
        return $this->hasMany(Document::class, 'tenant_identity_id', 'id');
    }

    public function tenantProfiles(): HasMany
    {
        return $this->hasMany(TenantProfile::class, 'tenant_identity_id', 'id');
    }

    public function tenantVerifications(): HasMany
    {
        return $this->hasMany(TenantVerification::class, 'tenant_identity_id', 'id');
    }

    public function creditAccount(): HasOne
    {
        return $this->hasOne(CreditAccount::class, 'tenant_identity_id', 'id');
    }

    public function tenantConsents(): HasMany
    {
        return $this->hasMany(TenantConsent::class, 'tenant_identity_id', 'id');
    }

    public function creditReports(): HasMany
    {
        return $this->hasMany(CreditReport::class, 'tenant_identity_id', 'id');
    }

    public function reportRecipients(): HasMany
    {
        return $this->hasMany(ReportRecipient::class, 'tenant_identity_id', 'id');
    }
}
