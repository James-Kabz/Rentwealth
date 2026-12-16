<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE journal_entries (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    business_key text NOT NULL,
    entry_kind text NOT NULL CHECK (entry_kind IN ('charge','collection','allocation','settlement','fee','refund','reversal','deposit','transfer','opening','correction')),
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','posted')),
    effective_at timestamptz NOT NULL,
    posted_at timestamptz,
    payment_id uuid,
    invoice_id uuid,
    settlement_id uuid,
    refund_id uuid,
    unit_transfer_id uuid,
    reverses_journal_entry_id uuid,
    description text NOT NULL,
    created_by_membership_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, business_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (status <> 'posted' OR posted_at IS NOT NULL),
    CHECK (num_nonnulls(payment_id, invoice_id, settlement_id, refund_id, unit_transfer_id) <= 1)
);

COMMENT ON TABLE journal_entries IS 'Posted balanced journal headers are immutable; corrections post linked reversals.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE journal_entries');
    }
};
