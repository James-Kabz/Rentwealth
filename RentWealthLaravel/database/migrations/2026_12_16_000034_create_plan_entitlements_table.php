<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE plan_entitlements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    plan_id uuid NOT NULL,
    feature_code text NOT NULL,
    limit_value bigint CHECK (limit_value IS NULL OR limit_value >= 0),
    enabled boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (plan_id, feature_code)
);

COMMENT ON TABLE plan_entitlements IS 'Named capabilities and unit/staff limits; NULL means unlimited.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE plan_entitlements');
    }
};
