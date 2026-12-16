<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable allowed/denied case access audit without copying personal score values into generic logs. */
class CreditReviewAccessLog extends RentWealthModel
{
    use AppendOnly;

    protected $table = 'credit_review_access_logs';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'accessed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function creditReviewAccessGrant(): BelongsTo
    {
        return $this->belongsTo(CreditReviewAccessGrant::class, 'credit_review_access_grant_id', 'id');
    }

    public function actorAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'actor_admin_id', 'id');
    }

    public function creditAccount(): BelongsTo
    {
        return $this->belongsTo(CreditAccount::class, 'credit_account_id', 'id');
    }
}
