<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** One canonical monthly assessment per tenant, across multiple leases; source corrections create a revision. */
class CreditCycle extends RentWealthModel
{
    protected $table = 'credit_cycles';

    protected $attributes = [
        'verified_month' => false,
    ];

    protected function casts(): array
    {
        return [
            'period_start' => 'immutable_date',
            'period_end' => 'immutable_date',
            'revision' => 'integer',
            'facts_as_of' => 'immutable_datetime',
            'verified_month' => 'boolean',
            'superseded_at' => 'immutable_datetime',
            'finalized_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function scorePolicyVersion(): BelongsTo
    {
        return $this->belongsTo(ScorePolicyVersion::class, 'score_policy_version_id', 'id');
    }

    public function supersedesCycle(): BelongsTo
    {
        return $this->belongsTo(CreditCycle::class, 'supersedes_cycle_id', 'id');
    }

    public function creditCycles(): HasMany
    {
        return $this->hasMany(CreditCycle::class, 'supersedes_cycle_id', 'id');
    }

    public function outcomeRule(): BelongsTo
    {
        return $this->belongsTo(ScoreRule::class, 'outcome_rule_id', 'id');
    }

    public function creditCycleInputs(): HasMany
    {
        return $this->hasMany(CreditCycleInput::class, 'credit_cycle_id', 'id');
    }

    public function creditScoreEvents(): HasMany
    {
        return $this->hasMany(CreditScoreEvent::class, 'credit_cycle_id', 'id');
    }

    public function creditDisputes(): HasMany
    {
        return $this->hasMany(CreditDispute::class, 'credit_cycle_id', 'id');
    }

    public function creditCycleExclusions(): HasMany
    {
        return $this->hasMany(CreditCycleExclusion::class, 'credit_cycle_id', 'id');
    }
}
