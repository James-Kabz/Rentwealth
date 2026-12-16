<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Immutable matching/reassignment audit for bad references and family/employer payers. */
class PaymentMatchingEvent extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'payment_matching_events';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'matched_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class, 'payment_id', 'id');
    }

    public function fromProperty(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'from_property_id', 'id');
    }

    public function toProperty(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'to_property_id', 'id');
    }

    public function fromTenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'from_tenant_profile_id', 'id');
    }

    public function toTenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'to_tenant_profile_id', 'id');
    }

    public function actorMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'actor_membership_id', 'id');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }
}
