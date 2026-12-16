<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Named credit reviewer, case, subject, minimal scopes, independent approval and expiry; not a super admin wildcard. */
class CreditReviewAccessGrant extends RentWealthModel
{
    protected $table = 'credit_review_access_grants';

    protected function casts(): array
    {
        return [
            'allowed_scopes' => \RentWealth\Casts\PostgresTextArray::class,
            'starts_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function creditReviewCase(): BelongsTo
    {
        return $this->belongsTo(CreditReviewCase::class, 'credit_review_case_id', 'id');
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }

    public function reviewerAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'reviewer_admin_id', 'id');
    }

    public function approvedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'approved_by_admin_id', 'id');
    }

    public function creditReviewAccessLogs(): HasMany
    {
        return $this->hasMany(CreditReviewAccessLog::class, 'credit_review_access_grant_id', 'id');
    }
}
