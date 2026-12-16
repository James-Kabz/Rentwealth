<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE journal_postings (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    journal_entry_id uuid NOT NULL,
    ledger_account_id uuid NOT NULL,
    side text NOT NULL CHECK (side IN ('debit','credit')),
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    line_number integer NOT NULL CHECK (line_number > 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, journal_entry_id, line_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE journal_postings IS 'Positive debit or credit lines; deferred constraint enforces balanced posted journals.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE journal_postings');
    }
};
