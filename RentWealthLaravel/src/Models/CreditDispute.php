<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Tenant challenge to scoring; reviewers correct evidence then replay the score stream. */
class CreditDispute extends RentWealthModel
{
    protected $table = 'credit_disputes';

    protected function casts(): array
    {
        return [
            'resolved_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function creditRecalculationRuns(): HasMany
    {
        return $this->hasMany(CreditRecalculationRun::class, 'trigger_dispute_id', 'id');
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function creditCycle(): BelongsTo
    {
        return $this->belongsTo(CreditCycle::class, 'credit_cycle_id', 'id');
    }

    public function openedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'opened_by_user_id', 'id');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function reviewedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'reviewed_by_admin_id', 'id');
    }

    public function resolutionDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'resolution_document_id', 'id');
    }

    public function creditReviewCases(): HasMany
    {
        return $this->hasMany(CreditReviewCase::class, 'credit_dispute_id', 'id');
    }
}
