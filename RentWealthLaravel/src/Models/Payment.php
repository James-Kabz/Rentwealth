<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Observed cash movement; unmatched third-party payments may have no tenant until verified matching. */
class Payment extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'payments';

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'provider_paid_at' => 'immutable_datetime',
            'verified_at' => 'immutable_datetime',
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

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function paymentIntent(): BelongsTo
    {
        return $this->belongsTo(PaymentIntent::class, 'payment_intent_id', 'id');
    }

    public function collectionReference(): BelongsTo
    {
        return $this->belongsTo(CollectionReference::class, 'collection_reference_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function confirmationEvent(): BelongsTo
    {
        return $this->belongsTo(ProviderWebhookEvent::class, 'confirmation_event_id', 'id');
    }

    public function matchedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'matched_by_membership_id', 'id');
    }

    public function paymentMatchingEvents(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'payment_id', 'id');
    }

    public function paymentAllocations(): HasMany
    {
        return $this->hasMany(PaymentAllocation::class, 'payment_id', 'id');
    }

    public function paymentReversals(): HasMany
    {
        return $this->hasMany(PaymentReversal::class, 'payment_id', 'id');
    }

    public function receipts(): HasMany
    {
        return $this->hasMany(Receipt::class, 'payment_id', 'id');
    }

    public function settlementItems(): HasMany
    {
        return $this->hasMany(SettlementItem::class, 'payment_id', 'id');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'payment_id', 'id');
    }

    public function refunds(): HasMany
    {
        return $this->hasMany(Refund::class, 'payment_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'payment_id', 'id');
    }

    public function verifiedPaymentDateCorrections(): HasMany
    {
        return $this->hasMany(VerifiedPaymentDateCorrection::class, 'payment_id', 'id');
    }
}
