<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE settlements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    payout_account_id uuid NOT NULL,
    provider_settlement_reference text NOT NULL,
    gross_minor bigint NOT NULL,
    fees_minor bigint NOT NULL,
    net_minor bigint NOT NULL,
    status text NOT NULL CHECK (status IN ('pending','paid','failed','reconciling','reconciled')),
    paid_at timestamptz,
    reconciled_by_membership_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, provider_settlement_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (gross_minor = fees_minor + net_minor)
);

COMMENT ON TABLE settlements IS 'Provider payout batch; does not determine the tenant paid date.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE settlements');
    }
};
