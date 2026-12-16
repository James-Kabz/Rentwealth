<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Immutable source facts per rent obligation, with verification snapshots and money provenance. */
class CreditCycleInput extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'credit_cycle_inputs';
    public const UPDATED_AT = null;

    protected $attributes = [
        'lender_funded_minor' => 0,
    ];

    protected function casts(): array
    {
        return [
            'amount_due_minor' => 'integer',
            'paid_on_time_minor' => 'integer',
            'paid_in_grace_minor' => 'integer',
            'paid_late_minor' => 'integer',
            'unpaid_minor' => 'integer',
            'lender_funded_minor' => 'integer',
            'days_late' => 'integer',
            'landlord_verified' => 'boolean',
            'property_verified' => 'boolean',
            'tenant_verified' => 'boolean',
            'all_milestones_met' => 'boolean',
            'arrears_carried' => 'boolean',
            'created_at' => 'immutable_datetime',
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

    public function creditCycle(): BelongsTo
    {
        return $this->belongsTo(CreditCycle::class, 'credit_cycle_id', 'id');
    }

    public function paymentObligation(): BelongsTo
    {
        return $this->belongsTo(PaymentObligation::class, 'payment_obligation_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function creditInputPayments(): HasMany
    {
        return $this->hasMany(CreditInputPayment::class, 'credit_cycle_input_id', 'id');
    }
}
