<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_score_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    recalculation_run_id uuid NOT NULL,
    credit_cycle_id uuid,
    score_rule_id uuid NOT NULL,
    sequence integer NOT NULL CHECK (sequence > 0),
    event_kind text NOT NULL CHECK (event_kind IN ('cycle_result','inactivity')),
    computed_delta integer NOT NULL,
    previous_score integer NOT NULL,
    result_score integer NOT NULL,
    effective_at timestamptz NOT NULL,
    evidence_digest char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (recalculation_run_id, sequence),
    UNIQUE (recalculation_run_id, credit_cycle_id),
    CHECK ((event_kind = 'cycle_result' AND credit_cycle_id IS NOT NULL) OR (event_kind = 'inactivity' AND credit_cycle_id IS NULL))
);

COMMENT ON TABLE credit_score_events IS 'Append-only ordered point ledger; clamp every event to its policy floor/ceiling.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_score_events');
    }
};
