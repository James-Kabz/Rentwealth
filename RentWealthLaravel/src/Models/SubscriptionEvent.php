<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable SaaS state and package change history. */
class SubscriptionEvent extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'subscription_events';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'occurred_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function subscription(): BelongsTo
    {
        return $this->belongsTo(OrganizationSubscription::class, 'subscription_id', 'id');
    }

    public function previousPlanPrice(): BelongsTo
    {
        return $this->belongsTo(PlanPrice::class, 'previous_plan_price_id', 'id');
    }

    public function newPlanPrice(): BelongsTo
    {
        return $this->belongsTo(PlanPrice::class, 'new_plan_price_id', 'id');
    }
}
