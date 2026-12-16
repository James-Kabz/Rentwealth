<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Minimum realistic rent and grace policy in local currency; never compare nominal KES with GBP. */
class CreditMarketRule extends RentWealthModel
{
    protected $table = 'credit_market_rules';

    protected function casts(): array
    {
        return [
            'minimum_monthly_rent_minor' => 'integer',
            'grace_tier_days' => 'integer',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function scorePolicyVersion(): BelongsTo
    {
        return $this->belongsTo(ScorePolicyVersion::class, 'score_policy_version_id', 'id');
    }
}
