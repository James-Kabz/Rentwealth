<?php

declare(strict_types=1);
namespace RentWealth\Authorization;

use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use RentWealth\Models\Property;
use RentWealth\Models\User;
use RentWealth\Tenancy\OrganizationContext;

/** Call from every HTTP/job command after authenticating the actor and workspace. */
final class PropertyPermissions
{
    public function __construct(private OrganizationContext $context) {}

    public function allows(User $actor, Property $property, string $permission): bool
    {
        if ($this->context->userId() !== $actor->getKey() || $this->context->id() !== $property->organization_id) {
            return false;
        }
        return (bool) DB::selectOne('SELECT rw_can_property(?, ?, ?, ?) AS allowed', [
            $actor->getKey(), $property->organization_id, $property->getKey(), $permission,
        ])->allowed;
    }

    public function authorize(User $actor, Property $property, string $permission): void
    {
        if (! $this->allows($actor, $property, $permission)) {
            throw new AuthorizationException('This action is outside your property permissions.');
        }
    }
}
