<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Permanent reference per lease assignment and tenant; never reassign old references. */
class CollectionReference extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'collection_references';

    protected function casts(): array
    {
        return [
            'active_from' => 'immutable_datetime',
            'retired_at' => 'immutable_datetime',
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

    public function unitAssignment(): BelongsTo
    {
        return $this->belongsTo(UnitAssignment::class, 'unit_assignment_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'collection_reference_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'collection_reference_id', 'id');
    }
}
