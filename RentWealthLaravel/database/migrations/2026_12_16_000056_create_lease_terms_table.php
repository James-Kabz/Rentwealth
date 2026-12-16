<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE lease_terms (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_id uuid NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    valid_from date NOT NULL,
    valid_until date,
    monthly_rent_minor bigint NOT NULL CHECK (monthly_rent_minor > 0),
    deposit_required_minor bigint NOT NULL CHECK (deposit_required_minor >= 0),
    due_day smallint NOT NULL CHECK (due_day BETWEEN 1 AND 31),
    grace_days smallint NOT NULL DEFAULT 0 CHECK (grace_days BETWEEN 0 AND 31),
    payment_mode text NOT NULL CHECK (payment_mode IN ('flexible_portions','agreed_installments')),
    proration_basis text NOT NULL CHECK (proration_basis IN ('actual_calendar_days','thirty_day','none')),
    accepted_at timestamptz,
    accepted_by_user_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, lease_id, version),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (valid_until IS NULL OR valid_until > valid_from)
);

COMMENT ON TABLE lease_terms IS 'Accepted, effective-dated financial snapshots; rent changes never rewrite past deadlines.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE lease_terms');
    }
};
