<?php

declare(strict_types=1);

namespace RentWealth\Models\Concerns;

use Illuminate\Database\Eloquent\Builder;
use LogicException;
use RentWealth\Tenancy\OrganizationContext;

trait BelongsToOrganization
{
    public static function bootBelongsToOrganization(): void
    {
        static::addGlobalScope('organization', function (Builder $query): void {
            $query->where($query->getModel()->qualifyColumn('organization_id'), app(OrganizationContext::class)->id());
        });
        static::creating(function ($model): void {
            $id = app(OrganizationContext::class)->id();
            if ($model->organization_id !== null && $model->organization_id !== $id) {
                throw new LogicException('Organization does not match the active workspace.');
            }
            $model->organization_id = $id;
        });
        $validate = function ($model): void {
            $id = app(OrganizationContext::class)->id();
            if ($model->getRawOriginal('organization_id') !== $id || $model->organization_id !== $id) {
                throw new LogicException('Workspace ownership cannot be reassigned.');
            }
        };
        static::updating($validate);
        static::deleting($validate);
    }
}
