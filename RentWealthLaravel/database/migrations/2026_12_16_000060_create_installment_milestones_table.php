<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE installment_milestones (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    installment_plan_id uuid NOT NULL,
    sequence smallint NOT NULL CHECK (sequence > 0),
    due_at timestamptz NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    grace_ends_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, installment_plan_id, sequence),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (grace_ends_at >= due_at)
);

COMMENT ON TABLE installment_milestones IS 'Milestones sum to the accepted tenant rent share for that period.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE installment_milestones');
    }
};
