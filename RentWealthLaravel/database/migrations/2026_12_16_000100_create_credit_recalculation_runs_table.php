<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_recalculation_runs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    score_policy_version_id uuid NOT NULL,
    reason text NOT NULL,
    trigger_dispute_id uuid,
    status text NOT NULL CHECK (status IN ('pending','running','completed','failed')),
    source_cutoff_at timestamptz NOT NULL,
    algorithm_hash char(64) NOT NULL,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_recalculation_runs IS 'New deterministic event stream after corrections; old streams/reports remain auditable.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_recalculation_runs');
    }
};
