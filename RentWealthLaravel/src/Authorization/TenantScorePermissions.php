<?php

declare(strict_types=1);
namespace RentWealth\Authorization;

use Illuminate\Support\Facades\DB;
use RentWealth\Models\CreditAccount;
use RentWealth\Models\User;

/** Private credit connection only; a platform role is never a blanket score grant. */
final class TenantScorePermissions
{
    public function owns(User $actor, CreditAccount $account): bool
    {
        return $actor->status === 'active'
            && $account->tenantIdentity()->where('user_id', $actor->getKey())->exists();
    }

    public function allowsCase(User $actor, string $accountId, string $accessGrantId, string $scope): bool
    {
        return (bool) DB::selectOne('SELECT rw_can_review_credit(?, ?, ?, ?) AS allowed', [
            $actor->getKey(), $accountId, $accessGrantId, $scope,
        ])->allowed;
    }
}
