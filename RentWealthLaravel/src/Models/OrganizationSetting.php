<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Typed financial defaults plus nonfinancial UI preferences. */
class OrganizationSetting extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'organization_settings';

    protected $attributes = [
        'allocation_order' => 'oldest_due_first',
        'grace_days' => 0,
        'preferences' => '{}',
    ];

    protected function casts(): array
    {
        return [
            'grace_days' => 'integer',
            'preferences' => 'array',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }
}
