<?php

declare(strict_types=1);

namespace RentWealth\Models;

use RentWealth\Models\Concerns\BelongsToOrganization;
use RentWealth\Models\Concerns\AppendOnly;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Independent payout-beneficiary checks; a change creates a new account/version requiring re-verification. */
class PayoutAccountVerification extends RentWealthModel
{
    use BelongsToOrganization, AppendOnly;

    protected $table = 'payout_account_verifications';
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return [
            'verified_at' => 'immutable_datetime',
            'expires_at' => 'immutable_datetime',
            'created_at' => 'immutable_datetime',
        ];
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id', 'id');
    }

    public function payoutAccount(): BelongsTo
    {
        return $this->belongsTo(PayoutAccount::class, 'payout_account_id', 'id');
    }

    public function reviewedByAdmin(): BelongsTo
    {
        return $this->belongsTo(PlatformAdmin::class, 'reviewed_by_admin_id', 'id');
    }
}
