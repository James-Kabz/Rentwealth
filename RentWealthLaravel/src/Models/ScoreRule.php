<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** One winning outcome per tenant month; all portions on time count as on-time rent. */
class ScoreRule extends RentWealthModel
{
    protected $table = 'score_rules';

    protected function casts(): array
    {
        return [
            'priority' => 'integer',
            'points_delta' => 'integer',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function scorePolicyVersion(): BelongsTo
    {
        return $this->belongsTo(ScorePolicyVersion::class, 'score_policy_version_id', 'id');
    }

    public function creditCycles(): HasMany
    {
        return $this->hasMany(CreditCycle::class, 'outcome_rule_id', 'id');
    }

    public function creditScoreEvents(): HasMany
    {
        return $this->hasMany(CreditScoreEvent::class, 'score_rule_id', 'id');
    }
}
