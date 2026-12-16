<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** API duplicate guard is scoped by workspace, actor and endpoint. */
class IdempotencyKey extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'idempotency_keys';

    protected function casts(): array
    {
        return [
            'expires_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function actorUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_user_id', 'id');
    }

    public function responseDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'response_document_id', 'id');
    }
}
