<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE deposit_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    tenant_profile_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    ledger_account_id uuid NOT NULL UNIQUE,
    required_minor bigint NOT NULL CHECK (required_minor >= 0),
    status text NOT NULL CHECK (status IN ('open','closing','closed')),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, tenant_profile_id, lease_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE deposit_accounts IS 'Lease-specific deposit liability, separate from rent and credit score inputs.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE deposit_accounts');
    }
};
