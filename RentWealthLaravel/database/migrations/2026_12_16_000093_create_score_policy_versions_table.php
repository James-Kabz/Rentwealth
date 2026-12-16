<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE score_policy_versions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    policy_code text NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    country_code char(2) NOT NULL,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','published','retired')),
    baseline_score integer NOT NULL DEFAULT 500,
    floor_score integer NOT NULL DEFAULT 300,
    ceiling_score integer NOT NULL DEFAULT 850,
    minimum_verified_months smallint NOT NULL DEFAULT 6 CHECK (minimum_verified_months >= 0),
    inactive_after_days integer NOT NULL DEFAULT 60 CHECK (inactive_after_days > 0),
    decay_interval_days integer CHECK (decay_interval_days IS NULL OR decay_interval_days > 0),
    decay_step_points integer CHECK (decay_step_points IS NULL OR decay_step_points > 0),
    decay_direction text NOT NULL DEFAULT 'above_baseline_only' CHECK (decay_direction IN ('above_baseline_only','toward_baseline')),
    lender_funded_positive_points boolean NOT NULL DEFAULT false,
    effective_from timestamptz,
    published_at timestamptz,
    approved_by_admin_id uuid,
    algorithm_hash char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (policy_code, version),
    CHECK (floor_score <= baseline_score AND baseline_score <= ceiling_score),
    CHECK (status <> 'published' OR (published_at IS NOT NULL AND effective_from IS NOT NULL AND approved_by_admin_id IS NOT NULL))
);

COMMENT ON TABLE score_policy_versions IS 'Immutable once published; deck point model is a draft, not a bank/FICO model.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE score_policy_versions');
    }
};
