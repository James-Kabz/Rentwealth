<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Transactional event envelope; business mutations commit with their downstream work. */
class OutboxEvent extends RentWealthModel
{
    protected $table = 'outbox_events';

    protected $attributes = [
        'attempt_count' => 0,
    ];

    protected function casts(): array
    {
        return [
            'redacted_payload' => 'array',
            'available_at' => 'immutable_datetime',
            'published_at' => 'immutable_datetime',
            'attempt_count' => 'integer',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }
}
