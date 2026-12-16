<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Approved reward accounting separate from tenant money. */
class ReferralReward extends RentWealthModel
{
    protected $table = 'referral_rewards';

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'paid_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function referral(): BelongsTo
    {
        return $this->belongsTo(Referral::class, 'referral_id', 'id');
    }

    public function approvedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'approved_by_admin_id', 'id');
    }
}
