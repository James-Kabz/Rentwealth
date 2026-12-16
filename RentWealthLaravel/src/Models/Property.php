<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** A property keeps its country, local currency and timezone. */
class Property extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'properties';

    protected function casts(): array
    {
        return [
            'address' => 'array',
            'management_started_on' => 'immutable_date',
            'management_ended_on' => 'immutable_date',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organizationInvitationProperties(): HasMany
    {
        return $this->hasMany(OrganizationInvitationProperty::class, 'property_id', 'id');
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'property_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function propertyOwnerships(): HasMany
    {
        return $this->hasMany(PropertyOwnership::class, 'property_id', 'id');
    }

    public function propertyAccessGrants(): HasMany
    {
        return $this->hasMany(PropertyAccessGrant::class, 'property_id', 'id');
    }

    public function units(): HasMany
    {
        return $this->hasMany(Unit::class, 'property_id', 'id');
    }

    public function propertyPayoutRoutes(): HasMany
    {
        return $this->hasMany(PropertyPayoutRoute::class, 'property_id', 'id');
    }

    public function managementAgreements(): HasMany
    {
        return $this->hasMany(ManagementAgreement::class, 'property_id', 'id');
    }

    public function leases(): HasMany
    {
        return $this->hasMany(Lease::class, 'property_id', 'id');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'property_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'property_id', 'id');
    }

    public function paymentMatchingEventsViaFromProperty(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'from_property_id', 'id');
    }

    public function paymentMatchingEventsViaToProperty(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'to_property_id', 'id');
    }

    public function collectionBlocks(): HasMany
    {
        return $this->hasMany(CollectionBlock::class, 'property_id', 'id');
    }
}
