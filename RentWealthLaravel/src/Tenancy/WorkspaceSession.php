<?php

declare(strict_types=1);

namespace RentWealth\Tenancy;

use Closure;
use Illuminate\Database\Connection;
use LogicException;

final class WorkspaceSession
{
    public function __construct(private OrganizationContext $context, private Connection $connection) {}

    /** Caller MUST authenticate the actor and authorize workspace membership or the specific platform review case first. */
    public function run(string $organizationId, string $userId, Closure $callback): mixed
    {
        if ($this->context->active()) {
            return $this->context->during($organizationId, $userId, $callback);
        }
        if ($this->connection->transactionLevel() !== 0) {
            throw new LogicException('WorkspaceSession must own the outer transaction so SET LOCAL cannot leak.');
        }
        return $this->connection->transaction(fn () => $this->context->during(
            $organizationId, $userId, function () use ($organizationId, $userId, $callback) {
                $this->connection->select("SELECT set_config('app.organization_id', ?, true), set_config('app.user_id', ?, true)", [$organizationId, $userId]);
                return $callback();
            },
        ));
    }
}
