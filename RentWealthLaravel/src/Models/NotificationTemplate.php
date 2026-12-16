<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** Versioned channel/language content; no hardcoded Kenyan billing date. */
class NotificationTemplate extends RentWealthModel
{
    protected $table = 'notification_templates';

    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'template_id', 'id');
    }
}
