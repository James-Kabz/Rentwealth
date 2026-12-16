<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_input_payments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    credit_cycle_input_id uuid NOT NULL,
    payment_allocation_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    effective_paid_at timestamptz NOT NULL,
    funding_source text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, credit_cycle_input_id, payment_allocation_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE credit_input_payments IS 'Links point-in-time rent evidence to exact verified payment allocations.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_input_payments');
    }
};
