<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable disclosure audit; evidence access does not grant bulk identity/profile access. */
class ReportAccessLog extends RentWealthModel
{
    use AppendOnly;

    protected $table = 'report_access_logs';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'accessed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function reportShareGrant(): BelongsTo
    {
        return $this->belongsTo(ReportShareGrant::class, 'report_share_grant_id', 'id');
    }

    public function accessedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'accessed_by_user_id', 'id');
    }

    public function reportRecipient(): BelongsTo
    {
        return $this->belongsTo(ReportRecipient::class, 'report_recipient_id', 'id');
    }
}
