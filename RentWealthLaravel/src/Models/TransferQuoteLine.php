<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Explicit old/new rent, credit, deposit top-up, refund and deduction calculations. */
class TransferQuoteLine extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'transfer_quote_lines';

    protected function casts(): array
    {
        return [
            'period_start' => 'immutable_date',
            'period_end' => 'immutable_date',
            'signed_amount_minor' => 'integer',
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

    public function transferQuote(): BelongsTo
    {
        return $this->belongsTo(TransferQuote::class, 'transfer_quote_id', 'id');
    }
}
