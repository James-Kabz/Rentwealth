<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE billing_runs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    run_key text NOT NULL,
    status text NOT NULL CHECK (status IN ('queued','running','completed','failed')),
    started_at timestamptz,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, run_key),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE billing_runs IS 'Idempotent periodic billing execution; retries never create duplicate rent.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE billing_runs');
    }
};
