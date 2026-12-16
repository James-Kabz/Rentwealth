<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Immutable confirmed-payment receipts; correction references supersede rather than overwrite. */
class Receipt extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'receipts';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'amount_minor' => 'integer',
            'issued_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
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

    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class, 'payment_id', 'id');
    }

    public function tenantProfile(): BelongsTo
    {
        return $this->belongsTo(TenantProfile::class, 'tenant_profile_id', 'id');
    }

    public function artifactDocument(): BelongsTo
    {
        return $this->belongsTo(Document::class, 'artifact_document_id', 'id');
    }

    public function supersedesReceipt(): BelongsTo
    {
        return $this->belongsTo(Receipt::class, 'supersedes_receipt_id', 'id');
    }

    public function receipts(): HasMany
    {
        return $this->hasMany(Receipt::class, 'supersedes_receipt_id', 'id');
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class, 'receipt_id', 'id');
    }
}
