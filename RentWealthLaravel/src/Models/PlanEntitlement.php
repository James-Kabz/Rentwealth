<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Named capabilities and unit/staff limits; NULL means unlimited. */
class PlanEntitlement extends RentWealthModel
{
    protected $table = 'plan_entitlements';

    protected $attributes = [
        'enabled' => true,
    ];

    protected function casts(): array
    {
        return [
            'limit_value' => 'integer',
            'enabled' => 'boolean',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function plan(): BelongsTo
    {
        return $this->belongsTo(Plan::class, 'plan_id', 'id');
    }
}
