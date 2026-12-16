<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE unit_transfers (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    tenant_profile_id uuid NOT NULL,
    old_assignment_id uuid NOT NULL,
    new_assignment_id uuid,
    target_unit_id uuid NOT NULL,
    effective_on date NOT NULL,
    status text NOT NULL CHECK (status IN ('requested','quoted','accepted','reserved','ready','completed','cancelled','expired')),
    approved_by_membership_id uuid,
    accepted_by_user_id uuid,
    accepted_quote_id uuid,
    reservation_expires_at timestamptz,
    completed_at timestamptz,
    idempotency_key text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, idempotency_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (new_assignment_id IS NULL OR new_assignment_id <> old_assignment_id)
);

COMMENT ON TABLE unit_transfers IS 'Approved same-workspace, same-currency unit upgrade/downgrade; current lease survives failure.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE unit_transfers');
    }
};
