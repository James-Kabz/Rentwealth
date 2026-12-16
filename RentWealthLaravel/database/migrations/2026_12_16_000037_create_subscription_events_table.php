<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE subscription_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    subscription_id uuid NOT NULL,
    event_type text NOT NULL,
    previous_plan_price_id uuid,
    new_plan_price_id uuid,
    occurred_at timestamptz NOT NULL,
    reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE subscription_events IS 'Immutable SaaS state and package change history.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE subscription_events');
    }
};
