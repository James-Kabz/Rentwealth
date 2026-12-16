<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Tenant, co-tenant or guarantor; explicit shares prevent duplicate full-rent scoring. */
class LeaseParty extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'lease_parties';

    protected function casts(): array
    {
        return [
            'rent_share_basis_points' => 'integer',
            'starts_on' => 'immutable_date',
            'ends_on' => 'immutable_date',
            'accepted_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function lease(): BelongsTo
    {
        return $this->belongsTo(Lease::class, 'lease_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }
}
