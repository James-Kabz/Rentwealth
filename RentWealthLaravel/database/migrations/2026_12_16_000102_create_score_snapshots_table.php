<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE score_snapshots (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    score_policy_version_id uuid NOT NULL,
    recalculation_run_id uuid NOT NULL,
    last_event_id uuid,
    score integer NOT NULL,
    verified_month_count integer NOT NULL CHECK (verified_month_count >= 0),
    has_active_arrears boolean NOT NULL,
    is_stale boolean NOT NULL,
    facts_as_of timestamptz NOT NULL,
    calculated_at timestamptz NOT NULL,
    source_digest char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE score_snapshots IS 'Immutable explainable score result tied to policy, cutoff, run and evidence digest.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE score_snapshots');
    }
};
