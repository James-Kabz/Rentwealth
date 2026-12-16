<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Administrative/provider collection pauses. Preserve receipts and prevent tenant score penalties in overlapping periods. */
class CollectionBlock extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'collection_blocks';

    protected function casts(): array
    {
        return [
            'starts_at' => 'immutable_datetime',
            'ends_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function recordedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'recorded_by_user_id', 'id');
    }

    public function sourceVerificationApplication(): BelongsTo
    {
        return $this->belongsTo(VerificationApplication::class, 'source_verification_application_id', 'id');
    }

    public function creditCycleExclusions(): HasMany
    {
        return $this->hasMany(CreditCycleExclusion::class, 'collection_block_id', 'id');
    }
}
