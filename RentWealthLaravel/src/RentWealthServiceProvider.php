<?php

declare(strict_types=1);

namespace RentWealth;

use Illuminate\Support\ServiceProvider;
use RentWealth\Tenancy\OrganizationContext;
use RentWealth\Tenancy\WorkspaceSession;

final class RentWealthServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->mergeConfigFrom(__DIR__.'/../config/rentwealth.php', 'rentwealth');
        $this->app->scoped(OrganizationContext::class, fn () => new OrganizationContext);
        $this->app->scoped(WorkspaceSession::class, fn ($app) => new WorkspaceSession(
            $app->make(OrganizationContext::class), $app->make('db')->connection(),
        ));
    }

    public function boot(): void
    {
        if (config('rentwealth.load_migrations', true)) {
            $this->loadMigrationsFrom(__DIR__.'/../database/migrations');
        }
    }
}
