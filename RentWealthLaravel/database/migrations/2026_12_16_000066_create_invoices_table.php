<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE invoices (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    tenant_profile_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    lease_term_id uuid NOT NULL,
    billing_run_id uuid,
    invoice_number text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','issued','void')),
    issued_at timestamptz,
    billing_key text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, invoice_number),
    UNIQUE (organization_id, billing_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (period_end > period_start)
);

COMMENT ON TABLE invoices IS 'Tenant share invoice; balances are derived from charges, corrections and verified allocations.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE invoices');
    }
};
