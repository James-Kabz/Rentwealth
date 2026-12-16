<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Immutable explainable score result tied to policy, cutoff, run and evidence digest. */
class ScoreSnapshot extends RentWealthModel
{
    use AppendOnly;

    protected $table = 'score_snapshots';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'score' => 'integer',
            'verified_month_count' => 'integer',
            'has_active_arrears' => 'boolean',
            'is_stale' => 'boolean',
            'facts_as_of' => 'immutable_datetime',
            'calculated_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function creditAccounts(): HasMany
    {
        return $this->hasMany(CreditAccount::class, 'current_snapshot_id', 'id');
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function scorePolicyVersion(): BelongsTo
    {
        return $this->belongsTo(ScorePolicyVersion::class, 'score_policy_version_id', 'id');
    }

    public function recalculationRun(): BelongsTo
    {
        return $this->belongsTo(CreditRecalculationRun::class, 'recalculation_run_id', 'id');
    }

    public function lastEvent(): BelongsTo
    {
        return $this->belongsTo(CreditScoreEvent::class, 'last_event_id', 'id');
    }

    public function creditReports(): HasMany
    {
        return $this->hasMany(CreditReport::class, 'score_snapshot_id', 'id');
    }
}
