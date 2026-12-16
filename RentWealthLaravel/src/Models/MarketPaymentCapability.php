<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Approved provider-country-currency-channel combinations; no universal Paystack assumption. */
class MarketPaymentCapability extends RentWealthModel
{
    protected $table = 'market_payment_capabilities';

    protected $attributes = [
        'status' => 'disabled',
        'supports_refunds' => false,
        'supports_direct_settlement' => false,
    ];

    protected function casts(): array
    {
        return [
            'supports_refunds' => 'boolean',
            'supports_direct_settlement' => 'boolean',
            'approved_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function provider(): BelongsTo
    {
        return $this->belongsTo(PaymentProvider::class, 'provider_id', 'id');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'market_payment_capability_id', 'id');
    }
}
