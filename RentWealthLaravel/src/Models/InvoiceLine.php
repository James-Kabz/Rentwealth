<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Rent, utility, deposit and fees stay distinct; only eligible rent enters the score. */
class InvoiceLine extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'invoice_lines';

    protected $attributes = [
        'tax_minor' => 0,
    ];

    protected function casts(): array
    {
        return [
            'line_number' => 'integer',
            'subtotal_minor' => 'integer',
            'tax_minor' => 'integer',
            'period_start' => 'immutable_date',
            'period_end' => 'immutable_date',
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

    public function invoice(): BelongsTo
    {
        return $this->belongsTo(Invoice::class, 'invoice_id', 'id');
    }

    public function paymentObligations(): HasMany
    {
        return $this->hasMany(PaymentObligation::class, 'invoice_line_id', 'id');
    }
}
