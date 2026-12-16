<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE subscription_usage (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    subscription_id uuid NOT NULL,
    metric_code text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    quantity bigint NOT NULL CHECK (quantity >= 0),
    measured_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, subscription_id, metric_code, period_start),
    UNIQUE (organization_id, id),
    CHECK (period_end > period_start)
);

COMMENT ON TABLE subscription_usage IS 'Usage per subscription metric and period; not an unaudited cached unit count.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE subscription_usage');
    }
};
