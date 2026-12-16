<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Verified provider inbox with duplicate guard and immutable evidence hash. */
class ProviderWebhookEvent extends RentWealthModel
{
    use BelongsToOrganization;

    protected $table = 'provider_webhook_events';

    protected function casts(): array
    {
        return [
            'signature_verified_at' => 'immutable_datetime',
            'received_at' => 'immutable_datetime',
            'processed_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function providerAccount(): BelongsTo
    {
        return $this->belongsTo(ProviderAccount::class, 'provider_account_id', 'id');
    }

    public function payloadDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'payload_document_id', 'id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class, 'confirmation_event_id', 'id');
    }

    public function paymentReversal(): HasOne
    {
        return $this->hasOne(PaymentReversal::class, 'provider_event_id', 'id');
    }
}
