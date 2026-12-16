<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Time-bounded review holds for evidence inconsistencies or collusion; not a free-form score edit. */
class CreditRiskFlag extends RentWealthModel
{
    protected $table = 'credit_risk_flags';

    protected function casts(): array
    {
        return [
            'resolved_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function sourceOrganization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'source_organization_id', 'id');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function raisedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'raised_by_admin_id', 'id');
    }

    public function resolvedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'resolved_by_admin_id', 'id');
    }

    public function creditReviewCases(): HasMany
    {
        return $this->hasMany(CreditReviewCase::class, 'credit_risk_flag_id', 'id');
    }
}
