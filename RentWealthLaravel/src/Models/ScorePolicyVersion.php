<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Immutable once published; deck point model is a draft, not a bank/FICO model. */
class ScorePolicyVersion extends RentWealthModel
{
    protected $table = 'score_policy_versions';

    protected $attributes = [
        'status' => 'draft',
        'baseline_score' => 500,
        'floor_score' => 300,
        'ceiling_score' => 850,
        'minimum_verified_months' => 6,
        'inactive_after_days' => 60,
        'decay_direction' => 'above_baseline_only',
        'lender_funded_positive_points' => false,
    ];

    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'baseline_score' => 'integer',
            'floor_score' => 'integer',
            'ceiling_score' => 'integer',
            'minimum_verified_months' => 'integer',
            'inactive_after_days' => 'integer',
            'decay_interval_days' => 'integer',
            'decay_step_points' => 'integer',
            'lender_funded_positive_points' => 'boolean',
            'effective_from' => 'immutable_datetime',
            'published_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function approvedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'approved_by_admin_id', 'id');
    }

    public function scoreRules(): HasMany
    {
        return $this->hasMany(ScoreRule::class, 'score_policy_version_id', 'id');
    }

    public function creditMarketRules(): HasMany
    {
        return $this->hasMany(CreditMarketRule::class, 'score_policy_version_id', 'id');
    }

    public function creditCycles(): HasMany
    {
        return $this->hasMany(CreditCycle::class, 'score_policy_version_id', 'id');
    }

    public function creditRecalculationRuns(): HasMany
    {
        return $this->hasMany(CreditRecalculationRun::class, 'score_policy_version_id', 'id');
    }

    public function scoreSnapshots(): HasMany
    {
        return $this->hasMany(ScoreSnapshot::class, 'score_policy_version_id', 'id');
    }
}
