<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Landlord collection adapter; secret-manager references only. */
class ProviderAccount extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'provider_accounts';

    protected $hidden = ['credentials_secret_ref', 'webhook_secret_ref'];

    protected function casts(): array
    {
        return [
            'verified_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function provider(): BelongsTo
    {
        return $this->belongsTo(PaymentProvider::class, 'provider_id', 'id');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function payoutAccounts(): HasMany
    {
        return $this->hasMany(PayoutAccount::class, 'provider_account_id', 'id');
    }

    public function collectionReferences(): HasMany
    {
        return $this->hasMany(CollectionReference::class, 'provider_account_id', 'id');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'provider_account_id', 'id');
    }

    public function providerWebhookEvents(): HasMany
    {
        return $this->hasMany(ProviderWebhookEvent::class, 'provider_account_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'provider_account_id', 'id');
    }

    public function settlements(): HasMany
    {
        return $this->hasMany(Settlement::class, 'provider_account_id', 'id');
    }

    public function refunds(): HasMany
    {
        return $this->hasMany(Refund::class, 'provider_account_id', 'id');
    }
}
