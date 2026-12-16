<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE transfer_quotes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    unit_transfer_id uuid NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    old_term_id uuid NOT NULL,
    new_term_id uuid,
    proration_basis text NOT NULL CHECK (proration_basis IN ('actual_calendar_days','thirty_day','none')),
    expires_at timestamptz NOT NULL,
    accepted_at timestamptz,
    superseded_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, unit_transfer_id, version),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE transfer_quotes IS 'Versioned transfer proposal; sums are line items, not silently overwritten balance columns.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE transfer_quotes');
    }
};
