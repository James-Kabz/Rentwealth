<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Owner authorisation to manage a particular property, with effective dates and authority evidence. */
class ManagementAgreement extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'management_agreements';

    protected $attributes = [
        'status' => 'draft',
    ];

    protected function casts(): array
    {
        return [
            'starts_on' => 'immutable_date',
            'ends_on' => 'immutable_date',
            'verified_at' => 'immutable_datetime',
            'revoked_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'management_agreement_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function property(): BelongsTo
    {
        return $this->belongsTo(Property::class, 'property_id', 'id');
    }

    public function propertyOwner(): BelongsTo
    {
        return $this->belongsTo(PropertyOwner::class, 'property_owner_id', 'id');
    }

    public function mandateDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'mandate_document_id', 'id');
    }

    public function verifiedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'verified_by_admin_id', 'id');
    }

    public function managementAgreementEvents(): HasMany
    {
        return $this->hasMany(ManagementAgreementEvent::class, 'management_agreement_id', 'id');
    }
}
