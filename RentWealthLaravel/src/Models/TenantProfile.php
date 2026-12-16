<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Landlord-local customer record linked to a portable tenant with verified onboarding. */
class TenantProfile extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'tenant_profiles';

    protected $attributes = [
        'status' => 'active',
    ];

    protected function casts(): array
    {
        return [
            'identity_link_verified_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function tenantIdentity(): BelongsTo
    {
        return $this->belongsTo(TenantIdentity::class, 'tenant_identity_id', 'id');
    }

    public function leaseParties(): HasMany
    {
        return $this->hasMany(LeaseParty::class, 'tenant_profile_id', 'id');
    }

    public function leaseInvitations(): HasMany
    {
        return $this->hasMany(LeaseInvitation::class, 'tenant_profile_id', 'id');
    }

    public function installmentPlans(): HasMany
    {
        return $this->hasMany(InstallmentPlan::class, 'tenant_profile_id', 'id');
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'tenant_profile_id', 'id');
    }

    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class, 'tenant_profile_id', 'id');
    }

    public function paymentObligations(): HasMany
    {
        return $this->hasMany(PaymentObligation::class, 'tenant_profile_id', 'id');
    }

    public function collectionReferences(): HasMany
    {
        return $this->hasMany(CollectionReference::class, 'tenant_profile_id', 'id');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'tenant_profile_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'tenant_profile_id', 'id');
    }

    public function paymentMatchingEventsViaFromTenantProfile(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'from_tenant_profile_id', 'id');
    }

    public function paymentMatchingEventsViaToTenantProfile(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'to_tenant_profile_id', 'id');
    }

    public function receipts(): HasMany
    {
        return $this->hasMany(Receipt::class, 'tenant_profile_id', 'id');
    }

    public function ledgerAccounts(): HasMany
    {
        return $this->hasMany(LedgerAccount::class, 'tenant_profile_id', 'id');
    }

    public function depositAccounts(): HasMany
    {
        return $this->hasMany(DepositAccount::class, 'tenant_profile_id', 'id');
    }

    public function creditCycleInputs(): HasMany
    {
        return $this->hasMany(CreditCycleInput::class, 'tenant_profile_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'tenant_profile_id', 'id');
    }

    public function maintenanceRequests(): HasMany
    {
        return $this->hasMany(MaintenanceRequest::class, 'tenant_profile_id', 'id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'tenant_profile_id', 'id');
    }
}
