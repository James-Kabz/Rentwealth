<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_cycles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    score_policy_version_id uuid NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    revision integer NOT NULL CHECK (revision > 0),
    status text NOT NULL CHECK (status IN ('provisional','final','excluded')),
    facts_as_of timestamptz NOT NULL,
    verified_month boolean NOT NULL DEFAULT false,
    supersedes_cycle_id uuid,
    superseded_at timestamptz,
    finalized_at timestamptz,
    outcome_rule_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    exclusion_reason text,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (credit_account_id, period_start, revision),
    CHECK (period_start = date_trunc('month',period_start)::date),
    CHECK (period_end = (period_start + INTERVAL '1 month')::date),
    CHECK (supersedes_cycle_id IS NULL OR supersedes_cycle_id <> id),
    CHECK (status <> 'excluded' OR (exclusion_reason IS NOT NULL AND NOT verified_month AND outcome_rule_id IS NULL))
);

COMMENT ON TABLE credit_cycles IS 'One canonical monthly assessment per tenant, across multiple leases; source corrections create a revision.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_cycles');
    }
};
