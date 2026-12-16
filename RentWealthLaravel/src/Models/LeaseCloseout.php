<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Final statement, inspection and debt retention; end of lease does not mean debt deletion. */
class LeaseCloseout extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'lease_closeouts';

    protected function casts(): array
    {
        return [
            'handover_on' => 'immutable_date',
            'tenant_accepted_at' => 'immutable_datetime',
            'completed_at' => 'immutable_datetime',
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

    public function unitAssignment(): BelongsTo
    {
        return $this->belongsTo(UnitAssignment::class, 'unit_assignment_id', 'id');
    }

    public function unitTransfer(): BelongsTo
    {
        return $this->belongsTo(UnitTransfer::class, 'unit_transfer_id', 'id');
    }

    public function inspectionDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'inspection_document_id', 'id');
    }

    public function approvedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'approved_by_membership_id', 'id');
    }
}
