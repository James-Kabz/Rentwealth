<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** Versioned public package identity; prices and entitlements are separate. */
class Plan extends RentWealthModel
{
    protected $table = 'plans';

    protected $attributes = [
        'active' => true,
    ];

    protected function casts(): array
    {
        return [
            'active' => 'boolean',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function planEntitlements(): HasMany
    {
        return $this->hasMany(PlanEntitlement::class, 'plan_id', 'id');
    }

    public function planPrices(): HasMany
    {
        return $this->hasMany(PlanPrice::class, 'plan_id', 'id');
    }
}
