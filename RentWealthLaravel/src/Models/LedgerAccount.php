<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Per-workspace, per-currency chart of accounts; no cross-currency balancing. */
class LedgerAccount extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'ledger_accounts';

    protected $attributes = [
        'active' => true,
    ];

    protected function casts(): array
    {
        return [
            'active' => 'boolean',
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

    public function lease(): BelongsTo
    {
        return $this->belongsTo(Lease::class, 'lease_id', 'id');
    }

    public function journalPostings(): HasMany
    {
        return $this->hasMany(JournalPosting::class, 'ledger_account_id', 'id');
    }

    public function depositAccount(): HasOne
    {
        return $this->hasOne(DepositAccount::class, 'ledger_account_id', 'id');
    }
}
