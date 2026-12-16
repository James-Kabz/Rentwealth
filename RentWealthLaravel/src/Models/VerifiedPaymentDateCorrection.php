<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Append-only approved provider/bank timing evidence, replayable by credit engine. */
class VerifiedPaymentDateCorrection extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'verified_payment_date_corrections';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'effective_paid_at' => 'immutable_datetime',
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

    public function paymentDispute(): BelongsTo
    {
        return $this->belongsTo(PaymentDispute::class, 'payment_dispute_id', 'id');
    }

    public function evidenceDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'evidence_document_id', 'id');
    }

    public function approvedByMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'approved_by_membership_id', 'id');
    }
}
