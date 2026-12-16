<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** Country reference; market rules are not hard-coded to Kenya. */
class Country extends ReferenceModel
{
    protected $table = 'countries';
    protected $primaryKey = 'code';

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function tenantIdentities(): HasMany
    {
        return $this->hasMany(TenantIdentity::class, 'residency_country_code', 'code');
    }

    public function marketPaymentCapabilities(): HasMany
    {
        return $this->hasMany(MarketPaymentCapability::class, 'country_code', 'code');
    }

    public function organizations(): HasMany
    {
        return $this->hasMany(Organization::class, 'country_code', 'code');
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'country_code', 'code');
    }

    public function planPrices(): HasMany
    {
        return $this->hasMany(PlanPrice::class, 'country_code', 'code');
    }

    public function properties(): HasMany
    {
        return $this->hasMany(Property::class, 'country_code', 'code');
    }

    public function providerAccounts(): HasMany
    {
        return $this->hasMany(ProviderAccount::class, 'country_code', 'code');
    }

    public function tenantVerifications(): HasMany
    {
        return $this->hasMany(TenantVerification::class, 'country_code', 'code');
    }

    public function scorePolicyVersions(): HasMany
    {
        return $this->hasMany(ScorePolicyVersion::class, 'country_code', 'code');
    }

    public function creditAccounts(): HasMany
    {
        return $this->hasMany(CreditAccount::class, 'home_country_code', 'code');
    }
}
