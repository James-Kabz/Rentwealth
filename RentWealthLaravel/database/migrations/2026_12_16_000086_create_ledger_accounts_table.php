<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE ledger_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    account_code text NOT NULL,
    account_name text NOT NULL,
    account_class text NOT NULL CHECK (account_class IN ('asset','liability','equity','income','expense')),
    tenant_profile_id uuid,
    lease_id uuid,
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, currency_code, account_code),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE ledger_accounts IS 'Per-workspace, per-currency chart of accounts; no cross-currency balancing.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE ledger_accounts');
    }
};
