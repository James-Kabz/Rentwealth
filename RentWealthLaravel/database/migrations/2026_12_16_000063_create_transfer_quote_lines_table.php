<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE transfer_quote_lines (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    transfer_quote_id uuid NOT NULL,
    line_kind text NOT NULL CHECK (line_kind IN ('old_rent','new_rent','prepaid_credit','deposit_transfer','deposit_topup','refund','deduction')),
    description text NOT NULL,
    period_start date,
    period_end date,
    signed_amount_minor bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE transfer_quote_lines IS 'Explicit old/new rent, credit, deposit top-up, refund and deduction calculations.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE transfer_quote_lines');
    }
};
