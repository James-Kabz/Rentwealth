<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Versioned transfer proposal; sums are line items, not silently overwritten balance columns. */
class TransferQuote extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'transfer_quotes';

    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'expires_at' => 'immutable_datetime',
            'accepted_at' => 'immutable_datetime',
            'superseded_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'accepted_quote_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function currency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'currency_code', 'code');
    }

    public function unitTransfer(): BelongsTo
    {
        return $this->belongsTo(UnitTransfer::class, 'unit_transfer_id', 'id');
    }

    public function oldTerm(): BelongsTo
    {
        return $this->belongsTo(LeaseTerm::class, 'old_term_id', 'id');
    }

    public function newTerm(): BelongsTo
    {
        return $this->belongsTo(LeaseTerm::class, 'new_term_id', 'id');
    }

    public function transferQuoteLines(): HasMany
    {
        return $this->hasMany(TransferQuoteLine::class, 'transfer_quote_id', 'id');
    }
}
