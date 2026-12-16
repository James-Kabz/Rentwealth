<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_market_rules (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    currency_code char(3) NOT NULL,
    score_policy_version_id uuid NOT NULL,
    minimum_monthly_rent_minor bigint NOT NULL CHECK (minimum_monthly_rent_minor >= 0),
    grace_tier_days smallint NOT NULL CHECK (grace_tier_days BETWEEN 0 AND 31),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (score_policy_version_id, currency_code),
    UNIQUE (id, currency_code)
);

COMMENT ON TABLE credit_market_rules IS 'Minimum realistic rent and grace policy in local currency; never compare nominal KES with GBP.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_market_rules');
    }
};
