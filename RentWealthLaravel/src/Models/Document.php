<?php

declare(strict_types=1);

namespace RentWealth\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Encrypted private object reference; never public document URLs or raw IDs in logs. */
class Document extends RentWealthModel
{
    protected $table = 'documents';

    protected $hidden = ['storage_key', 'encryption_key_ref'];

    protected function casts(): array
    {
        return [
            'retention_until' => 'immutable_date',
            'deleted_at' => 'immutable_datetime',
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

    public function uploadedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'uploaded_by_user_id', 'id');
    }

    public function supportMessages(): HasMany
    {
        return $this->hasMany(SupportMessage::class, 'attachment_document_id', 'id');
    }

    public function verificationEvidenceDocuments(): HasMany
    {
        return $this->hasMany(VerificationEvidenceDocument::class, 'document_id', 'id');
    }

    public function verificationChecks(): HasMany
    {
        return $this->hasMany(VerificationCheck::class, 'evidence_document_id', 'id');
    }

    public function propertyOwners(): HasMany
    {
        return $this->hasMany(PropertyOwner::class, 'contact_document_id', 'id');
    }

    public function managementAgreements(): HasMany
    {
        return $this->hasMany(ManagementAgreement::class, 'mandate_document_id', 'id');
    }

    public function leases(): HasMany
    {
        return $this->hasMany(Lease::class, 'accepted_document_id', 'id');
    }

    public function leaseCloseouts(): HasMany
    {
        return $this->hasMany(LeaseCloseout::class, 'inspection_document_id', 'id');
    }

    public function providerWebhookEvents(): HasMany
    {
        return $this->hasMany(ProviderWebhookEvent::class, 'payload_document_id', 'id');
    }

    public function paymentMatchingEvents(): HasMany
    {
        return $this->hasMany(PaymentMatchingEvent::class, 'evidence_document_id', 'id');
    }

    public function receipts(): HasMany
    {
        return $this->hasMany(Receipt::class, 'artifact_document_id', 'id');
    }

    public function tenantVerifications(): HasMany
    {
        return $this->hasMany(TenantVerification::class, 'evidence_document_id', 'id');
    }

    public function creditDisputesViaEvidenceDocument(): HasMany
    {
        return $this->hasMany(CreditDispute::class, 'evidence_document_id', 'id');
    }

    public function creditDisputesViaResolutionDocument(): HasMany
    {
        return $this->hasMany(CreditDispute::class, 'resolution_document_id', 'id');
    }

    public function creditRiskFlags(): HasMany
    {
        return $this->hasMany(CreditRiskFlag::class, 'evidence_document_id', 'id');
    }

    public function tenantConsents(): HasMany
    {
        return $this->hasMany(TenantConsent::class, 'evidence_document_id', 'id');
    }

    public function creditReports(): HasMany
    {
        return $this->hasMany(CreditReport::class, 'artifact_document_id', 'id');
    }

    public function documentAccessGrants(): HasMany
    {
        return $this->hasMany(DocumentAccessGrant::class, 'document_id', 'id');
    }

    public function paymentDisputes(): HasMany
    {
        return $this->hasMany(PaymentDispute::class, 'evidence_document_id', 'id');
    }

    public function verifiedPaymentDateCorrections(): HasMany
    {
        return $this->hasMany(VerifiedPaymentDateCorrection::class, 'evidence_document_id', 'id');
    }

    public function maintenanceUpdates(): HasMany
    {
        return $this->hasMany(MaintenanceUpdate::class, 'document_id', 'id');
    }

    public function idempotencyKeys(): HasMany
    {
        return $this->hasMany(IdempotencyKey::class, 'response_document_id', 'id');
    }
}
