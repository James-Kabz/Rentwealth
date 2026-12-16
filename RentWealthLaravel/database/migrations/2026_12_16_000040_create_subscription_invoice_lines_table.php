<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE subscription_invoice_lines (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    subscription_invoice_id uuid NOT NULL,
    description text NOT NULL,
    line_kind text NOT NULL CHECK (line_kind IN ('plan','proration','addon','tax','discount')),
    amount_minor bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK ((line_kind = 'discount' AND amount_minor <= 0) OR (line_kind <> 'discount' AND amount_minor >= 0))
);

COMMENT ON TABLE subscription_invoice_lines IS 'Immutable issued-price snapshots, including prorations and discounts.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE subscription_invoice_lines');
    }
};
