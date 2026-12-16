<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_cycle_inputs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    credit_cycle_id uuid NOT NULL,
    payment_obligation_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    amount_due_minor bigint NOT NULL CHECK (amount_due_minor >= 0),
    paid_on_time_minor bigint NOT NULL CHECK (paid_on_time_minor >= 0),
    paid_in_grace_minor bigint NOT NULL CHECK (paid_in_grace_minor >= 0),
    paid_late_minor bigint NOT NULL CHECK (paid_late_minor >= 0),
    unpaid_minor bigint NOT NULL CHECK (unpaid_minor >= 0),
    lender_funded_minor bigint NOT NULL DEFAULT 0 CHECK (lender_funded_minor >= 0),
    days_late integer NOT NULL CHECK (days_late >= 0),
    landlord_verified boolean NOT NULL,
    property_verified boolean NOT NULL,
    tenant_verified boolean NOT NULL,
    payment_mode text NOT NULL CHECK (payment_mode IN ('flexible_portions','agreed_installments')),
    all_milestones_met boolean NOT NULL,
    arrears_carried boolean NOT NULL,
    source_digest char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, credit_cycle_id, payment_obligation_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (amount_due_minor = paid_on_time_minor + paid_in_grace_minor + paid_late_minor + unpaid_minor),
    CHECK (lender_funded_minor <= paid_on_time_minor + paid_in_grace_minor + paid_late_minor)
);

COMMENT ON TABLE credit_cycle_inputs IS 'Immutable source facts per rent obligation, with verification snapshots and money provenance.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_cycle_inputs');
    }
};
