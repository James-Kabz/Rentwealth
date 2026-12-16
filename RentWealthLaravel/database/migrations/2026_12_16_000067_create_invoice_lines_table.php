<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE invoice_lines (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    invoice_id uuid NOT NULL,
    line_number smallint NOT NULL CHECK (line_number > 0),
    charge_kind text NOT NULL CHECK (charge_kind IN ('rent','utility','deposit','late_fee','service_fee','other')),
    description text NOT NULL,
    subtotal_minor bigint NOT NULL CHECK (subtotal_minor >= 0),
    tax_minor bigint NOT NULL DEFAULT 0 CHECK (tax_minor >= 0),
    period_start date,
    period_end date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, invoice_id, line_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE invoice_lines IS 'Rent, utility, deposit and fees stay distinct; only eligible rent enters the score.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE invoice_lines');
    }
};
