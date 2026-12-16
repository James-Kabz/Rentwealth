<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Append-only ordered point ledger; clamp every event to its policy floor/ceiling. */
class CreditScoreEvent extends RentWealthModel
{
    use AppendOnly;

    protected $table = 'credit_score_events';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'sequence' => 'integer',
            'computed_delta' => 'integer',
            'previous_score' => 'integer',
            'result_score' => 'integer',
            'effective_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function recalculationRun(): BelongsTo
    {
        return $this->belongsTo(CreditRecalculationRun::class, 'recalculation_run_id', 'id');
    }

    public function creditCycle(): BelongsTo
    {
        return $this->belongsTo(CreditCycle::class, 'credit_cycle_id', 'id');
    }

    public function scoreRule(): BelongsTo
    {
        return $this->belongsTo(ScoreRule::class, 'score_rule_id', 'id');
    }

    public function scoreSnapshots(): HasMany
    {
        return $this->hasMany(ScoreSnapshot::class, 'last_event_id', 'id');
    }
}
