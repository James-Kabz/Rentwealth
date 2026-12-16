<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Milestones sum to the accepted tenant rent share for that period. */
class InstallmentMilestone extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'installment_milestones';

    protected function casts(): array
    {
        return [
            'sequence' => 'integer',
            'due_at' => 'immutable_datetime',
            'amount_minor' => 'integer',
            'grace_ends_at' => 'immutable_datetime',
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

    public function installmentPlan(): BelongsTo
    {
        return $this->belongsTo(InstallmentPlan::class, 'installment_plan_id', 'id');
    }

    public function paymentObligations(): HasMany
    {
        return $this->hasMany(PaymentObligation::class, 'installment_milestone_id', 'id');
    }
}
