<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Append-only apply/release entries; no payment or obligation can be overallocated. */
class PaymentAllocation extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'payment_allocations';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'effective_at' => 'immutable_datetime',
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

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class, 'payment_id', 'id');
    }

    public function paymentObligation(): BelongsTo
    {
        return $this->belongsTo(PaymentObligation::class, 'payment_obligation_id', 'id');
    }

    public function unitTransfer(): BelongsTo
    {
        return $this->belongsTo(UnitTransfer::class, 'unit_transfer_id', 'id');
    }

    public function reversesAllocation(): BelongsTo
    {
        return $this->belongsTo(PaymentAllocation::class, 'reverses_allocation_id', 'id');
    }

    public function paymentAllocations(): HasMany
    {
        return $this->hasMany(PaymentAllocation::class, 'reverses_allocation_id', 'id');
    }

    public function depositMovement(): HasOne
    {
        return $this->hasOne(DepositMovement::class, 'source_allocation_id', 'id');
    }

    public function creditInputPayments(): HasMany
    {
        return $this->hasMany(CreditInputPayment::class, 'payment_allocation_id', 'id');
    }
}
