<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payment_reversals (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid NOT NULL,
    provider_event_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    reason text NOT NULL,
    effective_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, provider_event_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE payment_reversals IS 'Confirmed reversal/chargeback; release affected allocations in the same transaction.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payment_reversals');
    }
};
