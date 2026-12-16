<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organization_subscriptions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    plan_price_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('trialing','active','past_due','restricted','suspended','cancelled','archived')),
    trial_ends_at timestamptz,
    current_period_start timestamptz NOT NULL,
    current_period_end timestamptz NOT NULL,
    grace_ends_at timestamptz,
    cancel_at_period_end boolean NOT NULL DEFAULT false,
    ended_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (current_period_end > current_period_start)
);

COMMENT ON TABLE organization_subscriptions IS 'Workspace SaaS lifecycle; only one current subscription per workspace.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organization_subscriptions');
    }
};
