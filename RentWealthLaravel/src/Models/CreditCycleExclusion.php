<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable links from a score month to administrative payment blocks; excluded months produce no reward or penalty. */
class CreditCycleExclusion extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'credit_cycle_exclusions';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function creditCycle(): BelongsTo
    {
        return $this->belongsTo(CreditCycle::class, 'credit_cycle_id', 'id');
    }

    public function collectionBlock(): BelongsTo
    {
        return $this->belongsTo(CollectionBlock::class, 'collection_block_id', 'id');
    }
}
