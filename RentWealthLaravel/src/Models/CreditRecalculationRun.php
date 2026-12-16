<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** New deterministic event stream after corrections; old streams/reports remain auditable. */
class CreditRecalculationRun extends RentWealthModel
{
    protected $table = 'credit_recalculation_runs';

    protected function casts(): array
    {
        return [
            'source_cutoff_at' => 'immutable_datetime',
            'completed_at' => 'immutable_datetime',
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

    public function triggerDispute(): BelongsTo
    {
        return $this->belongsTo(CreditDispute::class, 'trigger_dispute_id', 'id');
    }

    public function creditScoreEvents(): HasMany
    {
        return $this->hasMany(CreditScoreEvent::class, 'recalculation_run_id', 'id');
    }

    public function scoreSnapshots(): HasMany
    {
        return $this->hasMany(ScoreSnapshot::class, 'recalculation_run_id', 'id');
    }
}
