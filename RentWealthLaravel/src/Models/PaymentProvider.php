<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** Provider adapter registry; Paystack is the initial adapter. */
class PaymentProvider extends RentWealthModel
{
    protected $table = 'payment_providers';

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function marketPaymentCapabilities(): HasMany
    {
        return $this->hasMany(MarketPaymentCapability::class, 'provider_id', 'id');
    }

    public function subscriptionPayments(): HasMany
    {
        return $this->hasMany(SubscriptionPayment::class, 'provider_id', 'id');
    }

    public function providerAccounts(): HasMany
    {
        return $this->hasMany(ProviderAccount::class, 'provider_id', 'id');
    }
}
