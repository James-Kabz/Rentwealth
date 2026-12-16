<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable delivery attempts/provider receipts; retries are observable. */
class NotificationAttempt extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'notification_attempts';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'attempt' => 'integer',
            'attempted_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function notification(): BelongsTo
    {
        return $this->belongsTo(Notification::class, 'notification_id', 'id');
    }
}
