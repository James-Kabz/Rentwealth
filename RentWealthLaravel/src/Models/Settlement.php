<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Provider payout batch; does not determine the tenant paid date. */
class Settlement extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'settlements';

    protected function casts(): array
    {
        return [
            'gross_minor' => 'integer',
            'fees_minor' => 'integer',
            'net_minor' => 'integer',
            'paid_at' => 'immutable_datetime',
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

    public function providerAccount(): BelongsTo
    {
        return $this->belongsTo(ProviderAccount::class, 'provider_account_id', 'id');
    }

    public function payoutAccount(): BelongsTo
    {
        return $this->belongsTo(PayoutAccount::class, 'payout_account_id', 'id');
    }

    public function reconciledByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'reconciled_by_membership_id', 'id');
    }

    public function settlementItems(): HasMany
    {
        return $this->hasMany(SettlementItem::class, 'settlement_id', 'id');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'settlement_id', 'id');
    }
}
