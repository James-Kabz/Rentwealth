<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Scorable amount due per milestone and debtor; unpaid portions age even with no payment. */
class PaymentObligation extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'payment_obligations';

    protected $attributes = [
        'credit_eligible' => false,
        'status' => 'active',
    ];

    protected function casts(): array
    {
        return [
            'due_at' => 'immutable_datetime',
            'grace_ends_at' => 'immutable_datetime',
            'amount_minor' => 'integer',
            'credit_eligible' => 'boolean',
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

    public function invoiceLine(): BelongsTo
    {
        return $this->belongsTo(InvoiceLine::class, 'invoice_line_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function installmentMilestone(): BelongsTo
    {
        return $this->belongsTo(InstallmentMilestone::class, 'installment_milestone_id', 'id');
    }

    public function obligationAdjustments(): HasMany
    {
        return $this->hasMany(ObligationAdjustment::class, 'payment_obligation_id', 'id');
    }

    public function paymentAllocations(): HasMany
    {
        return $this->hasMany(PaymentAllocation::class, 'payment_obligation_id', 'id');
    }

    public function paymentIntentTargets(): HasMany
    {
        return $this->hasMany(PaymentIntentTarget::class, 'payment_obligation_id', 'id');
    }

    public function creditCycleInputs(): HasMany
    {
        return $this->hasMany(CreditCycleInput::class, 'payment_obligation_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'payment_obligation_id', 'id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'payment_obligation_id', 'id');
    }
}
