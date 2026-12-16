<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Effective-dated plan prices in each market and currency. */
class PlanPrice extends RentWealthModel
{
    protected $table = 'plan_prices';

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'valid_from' => 'immutable_datetime',
            'valid_until' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function plan(): BelongsTo
    {
        return $this->belongsTo(Plan::class, 'plan_id', 'id');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function organizationSubscriptions(): HasMany
    {
        return $this->hasMany(OrganizationSubscription::class, 'plan_price_id', 'id');
    }

    public function subscriptionEventsViaPreviousPlanPrice(): HasMany
    {
        return $this->hasMany(SubscriptionEvent::class, 'previous_plan_price_id', 'id');
    }

    public function subscriptionEventsViaNewPlanPrice(): HasMany
    {
        return $this->hasMany(SubscriptionEvent::class, 'new_plan_price_id', 'id');
    }
}
