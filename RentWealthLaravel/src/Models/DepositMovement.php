<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Append-only deposit funding, agreed deductions, returns and paired same-owner transfers. */
class DepositMovement extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'deposit_movements';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'signed_amount_minor' => 'integer',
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

    public function depositAccount(): BelongsTo
    {
        return $this->belongsTo(DepositAccount::class, 'deposit_account_id', 'id');
    }

    public function sourceAllocation(): BelongsTo
    {
        return $this->belongsTo(PaymentAllocation::class, 'source_allocation_id', 'id');
    }

    public function refund(): BelongsTo
    {
        return $this->belongsTo(Refund::class, 'refund_id', 'id');
    }

    public function unitTransfer(): BelongsTo
    {
        return $this->belongsTo(UnitTransfer::class, 'unit_transfer_id', 'id');
    }

    public function journalEntry(): BelongsTo
    {
        return $this->belongsTo(JournalEntry::class, 'journal_entry_id', 'id');
    }
}
