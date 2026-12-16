<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE installment_plans (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_term_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    status text NOT NULL CHECK (status IN ('proposed','accepted','superseded','cancelled')),
    accepted_by_user_id uuid,
    accepted_at timestamptz,
    approved_by_membership_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (period_end > period_start)
);

COMMENT ON TABLE installment_plans IS 'Approved dates and amounts for a tenant share; approvals must precede affected deadlines.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE installment_plans');
    }
};
