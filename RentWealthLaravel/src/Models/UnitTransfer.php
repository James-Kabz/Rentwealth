<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Approved same-workspace, same-currency unit upgrade/downgrade; current lease survives failure. */
class UnitTransfer extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'unit_transfers';

    protected function casts(): array
    {
        return [
            'effective_on' => 'immutable_date',
            'reservation_expires_at' => 'immutable_datetime',
            'completed_at' => 'immutable_datetime',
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

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function oldAssignment(): BelongsTo
    {
        return $this->belongsTo(UnitAssignment::class, 'old_assignment_id', 'id');
    }

    public function newAssignment(): BelongsTo
    {
        return $this->belongsTo(UnitAssignment::class, 'new_assignment_id', 'id');
    }

    public function targetUnit(): BelongsTo
    {
        return $this->belongsTo(Unit::class, 'target_unit_id', 'id');
    }

    public function approvedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'approved_by_membership_id', 'id');
    }

    public function acceptedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'accepted_by_user_id', 'id');
    }

    public function acceptedQuote(): BelongsTo
    {
        return $this->belongsTo(TransferQuote::class, 'accepted_quote_id', 'id');
    }

    public function transferQuotes(): HasMany
    {
        return $this->hasMany(TransferQuote::class, 'unit_transfer_id', 'id');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'unit_transfer_id', 'id');
    }

    public function paymentAllocations(): HasMany
    {
        return $this->hasMany(PaymentAllocation::class, 'unit_transfer_id', 'id');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'unit_transfer_id', 'id');
    }

    public function depositMovements(): HasMany
    {
        return $this->hasMany(DepositMovement::class, 'unit_transfer_id', 'id');
    }
}
