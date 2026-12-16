<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Accepted, effective-dated financial snapshots; rent changes never rewrite past deadlines. */
class LeaseTerm extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'lease_terms';

    protected $attributes = [
        'grace_days' => 0,
    ];

    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'valid_from' => 'immutable_date',
            'valid_until' => 'immutable_date',
            'monthly_rent_minor' => 'integer',
            'deposit_required_minor' => 'integer',
            'due_day' => 'integer',
            'grace_days' => 'integer',
            'accepted_at' => 'immutable_datetime',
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

    public function lease(): BelongsTo
    {
        return $this->belongsTo(Lease::class, 'lease_id', 'id');
    }

    public function acceptedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'accepted_by_user_id', 'id');
    }

    public function installmentPlans(): HasMany
    {
        return $this->hasMany(InstallmentPlan::class, 'lease_term_id', 'id');
    }

    public function transferQuotesViaOldTerm(): HasMany
    {
        return $this->hasMany(TransferQuote::class, 'old_term_id', 'id');
    }

    public function transferQuotesViaNewTerm(): HasMany
    {
        return $this->hasMany(TransferQuote::class, 'new_term_id', 'id');
    }

    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class, 'lease_term_id', 'id');
    }
}
