<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE deposit_movements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    deposit_account_id uuid NOT NULL,
    movement_kind text NOT NULL CHECK (movement_kind IN ('funding','topup','deduction','refund','transfer_in','transfer_out','correction')),
    signed_amount_minor bigint NOT NULL CHECK (signed_amount_minor <> 0),
    source_allocation_id uuid UNIQUE,
    refund_id uuid,
    unit_transfer_id uuid,
    journal_entry_id uuid NOT NULL,
    effective_at timestamptz NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE deposit_movements IS 'Append-only deposit funding, agreed deductions, returns and paired same-owner transfers.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE deposit_movements');
    }
};
