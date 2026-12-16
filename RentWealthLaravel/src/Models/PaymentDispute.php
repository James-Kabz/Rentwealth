<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Payment/date disputes require evidence; submitting a dispute never edits paid dates. */
class PaymentDispute extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'payment_disputes';

    protected function casts(): array
    {
        return [
            'resolved_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class, 'payment_id', 'id');
    }

    public function paymentObligation(): BelongsTo
    {
        return $this->belongsTo(PaymentObligation::class, 'payment_obligation_id', 'id');
    }

    public function openedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'opened_by_user_id', 'id');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function reviewedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'reviewed_by_membership_id', 'id');
    }

    public function verifiedPaymentDateCorrections(): HasMany
    {
        return $this->hasMany(VerifiedPaymentDateCorrection::class, 'payment_dispute_id', 'id');
    }
}
