<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Approved dates and amounts for a tenant share; approvals must precede affected deadlines. */
class InstallmentPlan extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'installment_plans';

    protected function casts(): array
    {
        return [
            'period_start' => 'immutable_date',
            'period_end' => 'immutable_date',
            'accepted_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function leaseTerm(): BelongsTo
    {
        return $this->belongsTo(LeaseTerm::class, 'lease_term_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function acceptedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'accepted_by_user_id', 'id');
    }

    public function approvedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'approved_by_membership_id', 'id');
    }

    public function installmentMilestones(): HasMany
    {
        return $this->hasMany(InstallmentMilestone::class, 'installment_plan_id', 'id');
    }
}
