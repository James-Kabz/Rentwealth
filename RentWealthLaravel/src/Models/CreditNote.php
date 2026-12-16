<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Approved credit corrections; never edit issued original charge/payment history. */
class CreditNote extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'credit_notes';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'issued_at' => 'immutable_datetime',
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

    public function invoice(): BelongsTo
    {
        return $this->belongsTo(Invoice::class, 'invoice_id', 'id');
    }

    public function approvedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'approved_by_membership_id', 'id');
    }

    public function obligationAdjustments(): HasMany
    {
        return $this->hasMany(ObligationAdjustment::class, 'credit_note_id', 'id');
    }
}
