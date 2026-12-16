<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Landlord or agency workspace; billing state does not determine tenant behavior. */
class Organization extends RentWealthModel
{
    protected $table = 'organizations';

    protected $attributes = [
        'status' => 'onboarding',
    ];

    protected function casts(): array
    {
        return [
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function documents(): HasMany
    {
        return $this->hasMany(Document::class, 'organization_id', 'id');
    }

    public function platformAuditLogs(): HasMany
    {
        return $this->hasMany(PlatformAuditLog::class, 'organization_id', 'id');
    }

    public function supportTickets(): HasMany
    {
        return $this->hasMany(SupportTicket::class, 'organization_id', 'id');
    }

    public function supportMessages(): HasMany
    {
        return $this->hasMany(SupportMessage::class, 'organization_id', 'id');
    }

    public function supportAccessSessions(): HasMany
    {
        return $this->hasMany(SupportAccessSession::class, 'organization_id', 'id');
    }

    public function country(): BelongsTo
    {
        return $this->belongsTo(Country::class, 'country_code', 'code');
    }

    public function defaultCurrency(): BelongsTo
    {
        return $this->belongsTo(Currency::class, 'default_currency_code', 'code');
    }

    public function ownerUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_user_id', 'id');
    }

    public function organizationSetting(): HasOne
    {
        return $this->hasOne(OrganizationSetting::class, 'organization_id', 'id');
    }

    public function organizationMemberships(): HasMany
    {
        return $this->hasMany(OrganizationMembership::class, 'organization_id', 'id');
    }

    public function organizationRoles(): HasMany
    {
        return $this->hasMany(OrganizationRole::class, 'organization_id', 'id');
    }

    public function rolePermissions(): HasMany
    {
        return $this->hasMany(RolePermission::class, 'organization_id', 'id');
    }

    public function membershipRoles(): HasMany
    {
        return $this->hasMany(MembershipRole::class, 'organization_id', 'id');
    }

    public function organizationInvitations(): HasMany
    {
        return $this->hasMany(OrganizationInvitation::class, 'organization_id', 'id');
    }

    public function organizationStatusHistory(): HasMany
    {
        return $this->hasMany(OrganizationStatusHistory::class, 'organization_id', 'id');
    }

    public function organizationDeletionRequests(): HasMany
    {
        return $this->hasMany(OrganizationDeletionRequest::class, 'organization_id', 'id');
    }

    public function organizationInvitationProperties(): HasMany
    {
        return $this->hasMany(OrganizationInvitationProperty::class, 'organization_id', 'id');
    }

    public function verificationApplications(): HasMany
    {
        return $this->hasMany(VerificationApplication::class, 'organization_id', 'id');
    }

    public function verificationEvidenceRevisions(): HasMany
    {
        return $this->hasMany(VerificationEvidenceRevision::class, 'organization_id', 'id');
    }

    public function verificationEvidenceDocuments(): HasMany
    {
        return $this->hasMany(VerificationEvidenceDocument::class, 'organization_id', 'id');
    }

    public function verificationChecks(): HasMany
    {
        return $this->hasMany(VerificationCheck::class, 'organization_id', 'id');
    }

    public function verificationDecisions(): HasMany
    {
        return $this->hasMany(VerificationDecision::class, 'organization_id', 'id');
    }

    public function verificationApplicationEvents(): HasMany
    {
        return $this->hasMany(VerificationApplicationEvent::class, 'organization_id', 'id');
    }

    public function organizationSubscriptions(): HasMany
    {
        return $this->hasMany(OrganizationSubscription::class, 'organization_id', 'id');
    }

    public function subscriptionEvents(): HasMany
    {
        return $this->hasMany(SubscriptionEvent::class, 'organization_id', 'id');
    }

    public function subscriptionUsage(): HasMany
    {
        return $this->hasMany(SubscriptionUsage::class, 'organization_id', 'id');
    }

    public function subscriptionInvoices(): HasMany
    {
        return $this->hasMany(SubscriptionInvoice::class, 'organization_id', 'id');
    }

    public function subscriptionInvoiceLines(): HasMany
    {
        return $this->hasMany(SubscriptionInvoiceLine::class, 'organization_id', 'id');
    }

    public function subscriptionPayments(): HasMany
    {
        return $this->hasMany(SubscriptionPayment::class, 'organization_id', 'id');
    }

    public function propertyOwners(): HasMany
    {
        return $this->hasMany(PropertyOwner::class, 'organization_id', 'id');
    }

    public function properties(): HasMany
    {
        return $this->hasMany(Property::class, 'organization_id', 'id');
    }

    public function propertyOwnerships(): HasMany
    {
        return $this->hasMany(PropertyOwnership::class, 'organization_id', 'id');
    }

    public function propertyAccessGrants(): HasMany
    {
        return $this->hasMany(PropertyAccessGrant::class, 'organization_id', 'id');
    }

    public function unitTypes(): HasMany
    {
        return $this->hasMany(UnitType::class, 'organization_id', 'id');
    }

    public function units(): HasMany
    {
        return $this->hasMany(Unit::class, 'organization_id', 'id');
    }

    public function unitRates(): HasMany
    {
        return $this->hasMany(UnitRate::class, 'organization_id', 'id');
    }

    public function propertyPayoutRoutes(): HasMany
    {
        return $this->hasMany(PropertyPayoutRoute::class, 'organization_id', 'id');
    }

    public function propertyOwnerMemberships(): HasMany
    {
        return $this->hasMany(PropertyOwnerMembership::class, 'organization_id', 'id');
    }

    public function managementAgreements(): HasMany
    {
        return $this->hasMany(ManagementAgreement::class, 'organization_id', 'id');
    }

    public function managementAgreementEvents(): HasMany
    {
        return $this->hasMany(ManagementAgreementEvent::class, 'organization_id', 'id');
    }

    public function tenantProfiles(): HasMany
    {
        return $this->hasMany(TenantProfile::class, 'organization_id', 'id');
    }

    public function leases(): HasMany
    {
        return $this->hasMany(Lease::class, 'organization_id', 'id');
    }

    public function leaseParties(): HasMany
    {
        return $this->hasMany(LeaseParty::class, 'organization_id', 'id');
    }

    public function leaseTerms(): HasMany
    {
        return $this->hasMany(LeaseTerm::class, 'organization_id', 'id');
    }

    public function unitAssignments(): HasMany
    {
        return $this->hasMany(UnitAssignment::class, 'organization_id', 'id');
    }

    public function leaseInvitations(): HasMany
    {
        return $this->hasMany(LeaseInvitation::class, 'organization_id', 'id');
    }

    public function installmentPlans(): HasMany
    {
        return $this->hasMany(InstallmentPlan::class, 'organization_id', 'id');
    }

    public function installmentMilestones(): HasMany
    {
        return $this->hasMany(InstallmentMilestone::class, 'organization_id', 'id');
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'organization_id', 'id');
    }

    public function transferQuotes(): HasMany
    {
        return $this->hasMany(TransferQuote::class, 'organization_id', 'id');
    }

    public function transferQuoteLines(): HasMany
    {
        return $this->hasMany(TransferQuoteLine::class, 'organization_id', 'id');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'organization_id', 'id');
    }

    public function billingRuns(): HasMany
    {
        return $this->hasMany(BillingRun::class, 'organization_id', 'id');
    }

    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class, 'organization_id', 'id');
    }

    public function invoiceLines(): HasMany
    {
        return $this->hasMany(InvoiceLine::class, 'organization_id', 'id');
    }

    public function paymentObligations(): HasMany
    {
        return $this->hasMany(PaymentObligation::class, 'organization_id', 'id');
    }

    public function creditNotes(): HasMany
    {
        return $this->hasMany(CreditNote::class, 'organization_id', 'id');
    }

    public function obligationAdjustments(): HasMany
    {
        return $this->hasMany(ObligationAdjustment::class, 'organization_id', 'id');
    }

    public function providerAccounts(): HasMany
    {
        return $this->hasMany(ProviderAccount::class, 'organization_id', 'id');
    }

    public function payoutAccounts(): HasMany
    {
        return $this->hasMany(PayoutAccount::class, 'organization_id', 'id');
    }

    public function collectionReferences(): HasMany
    {
        return $this->hasMany(CollectionReference::class, 'organization_id', 'id');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'organization_id', 'id');
    }

    public function providerWebhookEvents(): HasMany
    {
        return $this->hasMany(ProviderWebhookEvent::class, 'organization_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'organization_id', 'id');
    }

    public function paymentMatchingEvents(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'organization_id', 'id');
    }

    public function paymentAllocations(): HasMany
    {
        return $this->hasMany(PaymentAllocation::class, 'organization_id', 'id');
    }

    public function paymentReversals(): HasMany
    {
        return $this->hasMany(PaymentReversal::class, 'organization_id', 'id');
    }

    public function receipts(): HasMany
    {
        return $this->hasMany(Receipt::class, 'organization_id', 'id');
    }

    public function settlements(): HasMany
    {
        return $this->hasMany(Settlement::class, 'organization_id', 'id');
    }

    public function settlementItems(): HasMany
    {
        return $this->hasMany(SettlementItem::class, 'organization_id', 'id');
    }

    public function payoutAccountVerifications(): HasMany
    {
        return $this->hasMany(PayoutAccountVerification::class, 'organization_id', 'id');
    }

    public function collectionBlocks(): HasMany
    {
        return $this->hasMany(CollectionBlock::class, 'organization_id', 'id');
    }

    public function paymentIntentTargets(): HasMany
    {
        return $this->hasMany(PaymentIntentTarget::class, 'organization_id', 'id');
    }

    public function ledgerAccounts(): HasMany
    {
        return $this->hasMany(LedgerAccount::class, 'organization_id', 'id');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'organization_id', 'id');
    }

    public function journalPostings(): HasMany
    {
        return $this->hasMany(JournalPosting::class, 'organization_id', 'id');
    }

    public function depositAccounts(): HasMany
    {
        return $this->hasMany(DepositAccount::class, 'organization_id', 'id');
    }

    public function refunds(): HasMany
    {
        return $this->hasMany(Refund::class, 'organization_id', 'id');
    }

    public function depositMovements(): HasMany
    {
        return $this->hasMany(DepositMovement::class, 'organization_id', 'id');
    }

    public function creditCycleInputs(): HasMany
    {
        return $this->hasMany(CreditCycleInput::class, 'organization_id', 'id');
    }

    public function creditInputPayments(): HasMany
    {
        return $this->hasMany(CreditInputPayment::class, 'organization_id', 'id');
    }

    public function creditRiskFlags(): HasMany
    {
        return $this->hasMany(CreditRiskFlag::class, 'source_organization_id', 'id');
    }

    public function creditCycleExclusions(): HasMany
    {
        return $this->hasMany(CreditCycleExclusion::class, 'organization_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'organization_id', 'id');
    }

    public function verifiedPaymentDateCorrections(): HasMany
    {
        return $this->hasMany(VerifiedPaymentDateCorrection::class, 'organization_id', 'id');
    }

    public function maintenanceRequests(): HasMany
    {
        return $this->hasMany(MaintenanceRequest::class, 'organization_id', 'id');
    }

    public function maintenanceUpdates(): HasMany
    {
        return $this->hasMany(MaintenanceUpdate::class, 'organization_id', 'id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'organization_id', 'id');
    }

    public function notificationAttempts(): HasMany
    {
        return $this->hasMany(NotificationAttempt::class, 'organization_id', 'id');
    }

    public function organizationAuditLogs(): HasMany
    {
        return $this->hasMany(OrganizationAuditLog::class, 'organization_id', 'id');
    }

    public function outboxEvents(): HasMany
    {
        return $this->hasMany(OutboxEvent::class, 'organization_id', 'id');
    }

    public function idempotencyKeys(): HasMany
    {
        return $this->hasMany(IdempotencyKey::class, 'organization_id', 'id');
    }

    public function referral(): HasOne
    {
        return $this->hasOne(Referral::class, 'referred_organization_id', 'id');
    }
}
