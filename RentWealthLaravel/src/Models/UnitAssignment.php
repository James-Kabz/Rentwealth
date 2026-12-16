<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Half-open occupancy [start,end); database prevents overlapping reservations/occupancy. */
class UnitAssignment extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'unit_assignments';

    protected function casts(): array
    {
        return [
            'starts_on' => 'immutable_date',
            'ends_on' => 'immutable_date',
            'reservation_expires_at' => 'immutable_datetime',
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

    public function unit(): BelongsTo
    {
        return $this->belongsTo(Unit::class, 'unit_id', 'id');
    }

    public function unitTransfersViaOldAssignment(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'old_assignment_id', 'id');
    }

    public function unitTransfersViaNewAssignment(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'new_assignment_id', 'id');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'unit_assignment_id', 'id');
    }

    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class, 'unit_assignment_id', 'id');
    }

    public function collectionReferences(): HasMany
    {
        return $this->hasMany(CollectionReference::class, 'unit_assignment_id', 'id');
    }

    public function maintenanceRequests(): HasMany
    {
        return $this->hasMany(MaintenanceRequest::class, 'unit_assignment_id', 'id');
    }
}
