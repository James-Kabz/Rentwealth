<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Idempotent initiated collection; not evidence that money arrived. */
class PaymentIntent extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'payment_intents';

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'expires_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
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

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function invoice(): BelongsTo
    {
        return $this->belongsTo(Invoice::class, 'invoice_id', 'id');
    }

    public function collectionReference(): BelongsTo
    {
        return $this->belongsTo(CollectionReference::class, 'collection_reference_id', 'id');
    }

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function marketPaymentCapability(): BelongsTo
    {
        return $this->belongsTo(MarketPaymentCapability::class, 'market_payment_capability_id', 'id');
    }

    public function payoutRoute(): BelongsTo
    {
        return $this->belongsTo(PropertyPayoutRoute::class, 'payout_route_id', 'id');
    }

    public function retryOfIntent(): BelongsTo
    {
        return $this->belongsTo(PaymentIntent::class, 'retry_of_intent_id', 'id');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'retry_of_intent_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'payment_intent_id', 'id');
    }

    public function paymentIntentTargets(): HasMany
    {
        return $this->hasMany(PaymentIntentTarget::class, 'payment_intent_id', 'id');
    }
}
