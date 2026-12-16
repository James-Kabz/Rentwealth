<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Exact requested portion targets; intentions are not cash and never reduce balances before verified allocation. */
class PaymentIntentTarget extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'payment_intent_targets';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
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

    public function paymentIntent(): BelongsTo
    {
        return $this->belongsTo(PaymentIntent::class, 'payment_intent_id', 'id');
    }

    public function paymentObligation(): BelongsTo
    {
        return $this->belongsTo(PaymentObligation::class, 'payment_obligation_id', 'id');
    }
}
