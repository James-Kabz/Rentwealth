<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Overpayment refund or deposit return; a deposit return does not undo paid-rent history. */
class Refund extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'refunds';

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'confirmed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'refund_id', 'id');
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

    public function depositAccount(): BelongsTo
    {
        return $this->belongsTo(DepositAccount::class, 'deposit_account_id', 'id');
    }

    public function providerAccount(): BelongsTo
    {
        return $this->belongsTo(ProviderAccount::class, 'provider_account_id', 'id');
    }

    public function approvedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'approved_by_membership_id', 'id');
    }

    public function depositMovements(): HasMany
    {
        return $this->hasMany(DepositMovement::class, 'refund_id', 'id');
    }
}
