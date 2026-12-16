<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Purpose-limited dispute or fraud review of one tenant account. General administration is insufficient. */
class CreditReviewCase extends RentWealthModel
{
    protected $table = 'credit_review_cases';

    protected $attributes = [
        'status' => 'open',
    ];

    protected function casts(): array
    {
        return [
            'opened_at' => 'immutable_datetime',
            'closed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function creditDispute(): BelongsTo
    {
        return $this->belongsTo(CreditDispute::class, 'credit_dispute_id', 'id');
    }

    public function creditRiskFlag(): BelongsTo
    {
        return $this->belongsTo(CreditRiskFlag::class, 'credit_risk_flag_id', 'id');
    }

    public function openedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'opened_by_user_id', 'id');
    }

    public function creditReviewAccessGrants(): HasMany
    {
        return $this->hasMany(CreditReviewAccessGrant::class, 'credit_review_case_id', 'id');
    }
}
