<?php

declare(strict_types=1);
namespace RentWealth\Authorization;

use Illuminate\Support\Facades\DB;
use LogicException;
use RentWealth\Tenancy\OrganizationContext;

/** Inside the short-signup transaction after creating the workspace and owner membership. */
final class WorkspaceRoleBootstrap
{
    public function __construct(private OrganizationContext $context) {}
    public function provision(): void
    {
        if (! $this->context->active() || $this->context->userId() === null) {
            throw new LogicException('An authenticated workspace context is required.');
        }
        DB::select('SELECT rw_bootstrap_workspace_roles(?, ?)', [$this->context->id(), $this->context->userId()]);
    }
}
