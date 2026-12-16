<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** User access to a workspace; property grants further narrow access. */
class OrganizationMembership extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'organization_memberships';

    protected $attributes = [
        'status' => 'invited',
    ];

    protected function casts(): array
    {
        return [
            'joined_at' => 'immutable_datetime',
            'ended_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function supportTickets(): HasMany
    {
        return $this->hasMany(SupportTicket::class, 'opened_by_membership_id', 'id');
    }

    public function supportAccessSessions(): HasMany
    {
        return $this->hasMany(SupportAccessSession::class, 'approved_by_membership_id', 'id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id', 'id');
    }

    public function membershipRolesViaMembership(): HasMany
    {
        return $this->hasMany(MembershipRole::class, 'membership_id', 'id');
    }

    public function membershipRolesViaGrantedByMembership(): HasMany
    {
        return $this->hasMany(MembershipRole::class, 'granted_by_membership_id', 'id');
    }

    public function organizationInvitations(): HasMany
    {
        return $this->hasMany(OrganizationInvitation::class, 'invited_by_membership_id', 'id');
    }

    public function organizationDeletionRequests(): HasMany
    {
        return $this->hasMany(OrganizationDeletionRequest::class, 'requested_by_membership_id', 'id');
    }

    public function propertyAccessGrants(): HasMany
    {
        return $this->hasMany(PropertyAccessGrant::class, 'granted_by_membership_id', 'id');
    }

    public function propertyPayoutRoutes(): HasMany
    {
        return $this->hasMany(PropertyPayoutRoute::class, 'approved_by_membership_id', 'id');
    }

    public function propertyOwnerMembershipsViaMembership(): HasMany
    {
        return $this->hasMany(PropertyOwnerMembership::class, 'membership_id', 'id');
    }

    public function propertyOwnerMembershipsViaVerifiedByMembership(): HasMany
    {
        return $this->hasMany(PropertyOwnerMembership::class, 'verified_by_membership_id', 'id');
    }

    public function installmentPlans(): HasMany
    {
        return $this->hasMany(InstallmentPlan::class, 'approved_by_membership_id', 'id');
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'approved_by_membership_id', 'id');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'approved_by_membership_id', 'id');
    }

    public function creditNotes(): HasMany
    {
        return $this->hasMany(CreditNote::class, 'approved_by_membership_id', 'id');
    }

    public function obligationAdjustments(): HasMany
    {
        return $this->hasMany(ObligationAdjustment::class, 'approved_by_membership_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'matched_by_membership_id', 'id');
    }

    public function paymentMatchingEvents(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'actor_membership_id', 'id');
    }

    public function settlements(): HasMany
    {
        return $this->hasMany(Settlement::class, 'reconciled_by_membership_id', 'id');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'created_by_membership_id', 'id');
    }

    public function refunds(): HasMany
    {
        return $this->hasMany(Refund::class, 'approved_by_membership_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'reviewed_by_membership_id', 'id');
    }

    public function verifiedPaymentDateCorrections(): HasMany
    {
        return $this->hasMany(VerifiedPaymentDateCorrection::class, 'approved_by_membership_id', 'id');
    }

    public function maintenanceRequests(): HasMany
    {
        return $this->hasMany(MaintenanceRequest::class, 'assigned_membership_id', 'id');
    }
}
