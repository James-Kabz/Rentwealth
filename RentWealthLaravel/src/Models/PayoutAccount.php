<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Verified destination; account/token details are encrypted, not raw bank credentials. */
class PayoutAccount extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'payout_accounts';

    protected $hidden = ['account_token_ciphertext'];

    protected function casts(): array
    {
        return [
            'verified_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function propertyPayoutRoutes(): HasMany
    {
        return $this->hasMany(PropertyPayoutRoute::class, 'payout_account_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function providerAccount(): BelongsTo
    {
        return $this->belongsTo(ProviderAccount::class, 'provider_account_id', 'id');
    }

    public function settlements(): HasMany
    {
        return $this->hasMany(Settlement::class, 'payout_account_id', 'id');
    }

    public function payoutAccountVerifications(): HasMany
    {
        return $this->hasMany(PayoutAccountVerification::class, 'payout_account_id', 'id');
    }
}
