<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

/** ISO currency and minor-unit exponent; all money uses integers. */
class Currency extends ReferenceModel
{
    protected $table = 'currencies';
    protected $primaryKey = 'code';

    protected function casts(): array
    {
        return [
            'minor_unit_exponent' => 'integer',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function marketPaymentCapabilities(): HasMany
    {
        return $this->hasMany(MarketPaymentCapability::class, 'currency_code', 'code');
    }

    public function organizations(): HasMany
    {
        return $this->hasMany(Organization::class, 'default_currency_code', 'code');
    }

    public function planPrices(): HasMany
    {
        return $this->hasMany(PlanPrice::class, 'currency_code', 'code');
    }

    public function organizationSubscriptions(): HasMany
    {
        return $this->hasMany(OrganizationSubscription::class, 'currency_code', 'code');
    }

    public function subscriptionInvoices(): HasMany
    {
        return $this->hasMany(SubscriptionInvoice::class, 'currency_code', 'code');
    }

    public function subscriptionInvoiceLines(): HasMany
    {
        return $this->hasMany(SubscriptionInvoiceLine::class, 'currency_code', 'code');
    }

    public function subscriptionPayments(): HasMany
    {
        return $this->hasMany(SubscriptionPayment::class, 'currency_code', 'code');
    }

    public function properties(): HasMany
    {
        return $this->hasMany(Property::class, 'currency_code', 'code');
    }

    public function units(): HasMany
    {
        return $this->hasMany(Unit::class, 'currency_code', 'code');
    }

    public function unitRates(): HasMany
    {
        return $this->hasMany(UnitRate::class, 'currency_code', 'code');
    }

    public function propertyPayoutRoutes(): HasMany
    {
        return $this->hasMany(PropertyPayoutRoute::class, 'currency_code', 'code');
    }

    public function leases(): HasMany
    {
        return $this->hasMany(Lease::class, 'currency_code', 'code');
    }

    public function leaseTerms(): HasMany
    {
        return $this->hasMany(LeaseTerm::class, 'currency_code', 'code');
    }

    public function unitAssignments(): HasMany
    {
        return $this->hasMany(UnitAssignment::class, 'currency_code', 'code');
    }

    public function installmentPlans(): HasMany
    {
        return $this->hasMany(InstallmentPlan::class, 'currency_code', 'code');
    }

    public function installmentMilestones(): HasMany
    {
        return $this->hasMany(InstallmentMilestone::class, 'currency_code', 'code');
    }

    public function unitTransfers(): HasMany
    {
        return $this->hasMany(UnitTransfer::class, 'currency_code', 'code');
    }

    public function transferQuotes(): HasMany
    {
        return $this->hasMany(TransferQuote::class, 'currency_code', 'code');
    }

    public function transferQuoteLines(): HasMany
    {
        return $this->hasMany(TransferQuoteLine::class, 'currency_code', 'code');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'currency_code', 'code');
    }

    public function invoices(): HasMany
    {
        return $this->hasMany(Invoice::class, 'currency_code', 'code');
    }

    public function invoiceLines(): HasMany
    {
        return $this->hasMany(InvoiceLine::class, 'currency_code', 'code');
    }

    public function paymentObligations(): HasMany
    {
        return $this->hasMany(PaymentObligation::class, 'currency_code', 'code');
    }

    public function creditNotes(): HasMany
    {
        return $this->hasMany(CreditNote::class, 'currency_code', 'code');
    }

    public function obligationAdjustments(): HasMany
    {
        return $this->hasMany(ObligationAdjustment::class, 'currency_code', 'code');
    }

    public function payoutAccounts(): HasMany
    {
        return $this->hasMany(PayoutAccount::class, 'currency_code', 'code');
    }

    public function collectionReferences(): HasMany
    {
        return $this->hasMany(CollectionReference::class, 'currency_code', 'code');
    }

    public function paymentIntents(): HasMany
    {
        return $this->hasMany(PaymentIntent::class, 'currency_code', 'code');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'currency_code', 'code');
    }

    public function paymentAllocations(): HasMany
    {
        return $this->hasMany(PaymentAllocation::class, 'currency_code', 'code');
    }

    public function paymentReversals(): HasMany
    {
        return $this->hasMany(PaymentReversal::class, 'currency_code', 'code');
    }

    public function receipts(): HasMany
    {
        return $this->hasMany(Receipt::class, 'currency_code', 'code');
    }

    public function settlements(): HasMany
    {
        return $this->hasMany(Settlement::class, 'currency_code', 'code');
    }

    public function settlementItems(): HasMany
    {
        return $this->hasMany(SettlementItem::class, 'currency_code', 'code');
    }

    public function paymentIntentTargets(): HasMany
    {
        return $this->hasMany(PaymentIntentTarget::class, 'currency_code', 'code');
    }

    public function ledgerAccounts(): HasMany
    {
        return $this->hasMany(LedgerAccount::class, 'currency_code', 'code');
    }

    public function journalEntries(): HasMany
    {
        return $this->hasMany(JournalEntry::class, 'currency_code', 'code');
    }

    public function journalPostings(): HasMany
    {
        return $this->hasMany(JournalPosting::class, 'currency_code', 'code');
    }

    public function depositAccounts(): HasMany
    {
        return $this->hasMany(DepositAccount::class, 'currency_code', 'code');
    }

    public function refunds(): HasMany
    {
        return $this->hasMany(Refund::class, 'currency_code', 'code');
    }

    public function depositMovements(): HasMany
    {
        return $this->hasMany(DepositMovement::class, 'currency_code', 'code');
    }

    public function creditMarketRules(): HasMany
    {
        return $this->hasMany(CreditMarketRule::class, 'currency_code', 'code');
    }

    public function creditCycleInputs(): HasMany
    {
        return $this->hasMany(CreditCycleInput::class, 'currency_code', 'code');
    }

    public function creditInputPayments(): HasMany
    {
        return $this->hasMany(CreditInputPayment::class, 'currency_code', 'code');
    }

    public function referralRewards(): HasMany
    {
        return $this->hasMany(ReferralReward::class, 'currency_code', 'code');
    }
}
