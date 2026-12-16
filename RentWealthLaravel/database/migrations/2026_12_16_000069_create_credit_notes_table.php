<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_notes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    invoice_id uuid NOT NULL,
    note_number text NOT NULL,
    reason text NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    issued_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, note_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE credit_notes IS 'Approved credit corrections; never edit issued original charge/payment history.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_notes');
    }
};
