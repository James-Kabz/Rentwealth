<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Posted balanced journal headers are immutable; corrections post linked reversals. */
class JournalEntry extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'journal_entries';

    protected $attributes = [
        'status' => 'draft',
    ];

    protected function casts(): array
    {
        return [
            'effective_at' => 'immutable_datetime',
            'posted_at' => 'immutable_datetime',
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

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class, 'payment_id', 'id');
    }

    public function invoice(): BelongsTo
    {
        return $this->belongsTo(Invoice::class, 'invoice_id', 'id');
    }

    public function settlement(): BelongsTo
    {
        return $this->belongsTo(Settlement::class, 'settlement_id', 'id');
    }

    public function refund(): BelongsTo
    {
        return $this->belongsTo(Refund::class, 'refund_id', 'id');
    }

    public function unitTransfer(): BelongsTo
    {
        return $this->belongsTo(UnitTransfer::class, 'unit_transfer_id', 'id');
    }

    public function reversesJournalEntry(): BelongsTo
    {
        return $this->belongsTo(JournalEntry::class, 'reverses_journal_entry_id', 'id');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'reverses_journal_entry_id', 'id');
    }

    public function createdByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'created_by_membership_id', 'id');
    }

    public function journalPostings(): HasMany
    {
        return $this->hasMany(JournalPosting::class, 'journal_entry_id', 'id');
    }

    public function depositMovements(): HasMany
    {
        return $this->hasMany(DepositMovement::class, 'journal_entry_id', 'id');
    }
}
