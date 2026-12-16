<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Contract identity. Renewal creates a new term; transfer can create a linked replacement lease. */
class Lease extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'leases';

    protected $attributes = [
        'status' => 'draft',
    ];

    protected function casts(): array
    {
        return [
            'starts_on' => 'immutable_date',
            'ends_on' => 'immutable_date',
            'activated_at' => 'immutable_datetime',
            'ended_at' => 'immutable_datetime',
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

    public function previousLease(): BelongsTo
    {
        return $this->belongsTo(Lease::class, 'previous_lease_id', 'id');
    }

    public function leases(): HasMany
    {
        return $this->hasMany(Lease::class, 'previous_lease_id', 'id');
    }

    public function acceptedDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'accepted_document_id', 'id');
    }

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function leaseParties(): HasMany
    {
        return $this->hasMany(LeaseParty::class, 'lease_id', 'id');
    }

    public function leaseTerms(): HasMany
    {
        return $this->hasMany(LeaseTerm::class, 'lease_id', 'id');
    }

    public function unitAssignments(): HasMany
    {
        return $this->hasMany(UnitAssignment::class, 'lease_id', 'id');
    }

    public function leaseInvitations(): HasMany
    {
        return $this->hasMany(LeaseInvitation::class, 'lease_id', 'id');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'lease_id', 'id');
    }

    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class, 'lease_id', 'id');
    }

    public function ledgerAccounts(): HasMany
    {
        return $this->hasMany(LedgerAccount::class, 'lease_id', 'id');
    }

    public function depositAccounts(): HasMany
    {
        return $this->hasMany(DepositAccount::class, 'lease_id', 'id');
    }
}
