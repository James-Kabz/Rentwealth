<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Permanent portable score account. Current snapshot is a pointer to evidence, not an editable points total. */
class CreditAccount extends RentWealthModel
{
    protected $table = 'credit_accounts';

    protected $attributes = [
        'status' => 'building',
    ];

    protected function casts(): array
    {
        return [
            'last_verified_activity_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function tenantIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'tenant_identity_id', 'id');
    }

    public function homeCountry(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'home_country_code', 'code');
    }

    public function currentSnapshot(): BelongsTo
    {
        return $this->belongsTo(ScoreSnapshot::class, 'current_snapshot_id', 'id');
    }

    public function creditCycles(): HasMany
    {
        return $this->hasMany(CreditCycle::class, 'credit_account_id', 'id');
    }

    public function creditRecalculationRuns(): HasMany
    {
        return $this->hasMany(CreditRecalculationRun::class, 'credit_account_id', 'id');
    }

    public function creditScoreEvents(): HasMany
    {
        return $this->hasMany(CreditScoreEvent::class, 'credit_account_id', 'id');
    }

    public function scoreSnapshots(): HasMany
    {
        return $this->hasMany(ScoreSnapshot::class, 'credit_account_id', 'id');
    }

    public function creditDisputes(): HasMany
    {
        return $this->hasMany(CreditDispute::class, 'credit_account_id', 'id');
    }

    public function creditRiskFlags(): HasMany
    {
        return $this->hasMany(CreditRiskFlag::class, 'credit_account_id', 'id');
    }

    public function creditReviewCases(): HasMany
    {
        return $this->hasMany(CreditReviewCase::class, 'credit_account_id', 'id');
    }

    public function creditReviewAccessGrants(): HasMany
    {
        return $this->hasMany(CreditReviewAccessGrant::class, 'credit_account_id', 'id');
    }

    public function creditReviewAccessLogs(): HasMany
    {
        return $this->hasMany(CreditReviewAccessLog::class, 'credit_account_id', 'id');
    }
}
