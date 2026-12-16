<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Tenant service route attached to an assignment; independent of lender participation. */
class MaintenanceRequest extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'maintenance_requests';

    protected function casts(): array
    {
        return [
            'resolved_at' => 'immutable_datetime',
            'tenant_confirmed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function unitAssignment(): BelongsTo
    {
        return $this->belongsTo(UnitAssignment::class, 'unit_assignment_id', 'id');
    }

    public function assignedMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'assigned_membership_id', 'id');
    }

    public function maintenanceUpdates(): HasMany
    {
        return $this->hasMany(MaintenanceUpdate::class, 'maintenance_request_id', 'id');
    }
}
