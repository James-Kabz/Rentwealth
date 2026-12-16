<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE settlement_items (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    settlement_id uuid NOT NULL,
    payment_id uuid NOT NULL,
    provider_item_reference text NOT NULL,
    payment_reversal_id uuid,
    item_kind text NOT NULL CHECK (item_kind IN ('collection','reversal','adjustment')),
    gross_minor bigint NOT NULL,
    fee_minor bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, settlement_id, provider_item_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE settlement_items IS 'Maps each collection or reversal to payout evidence and disclosed fees.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE settlement_items');
    }
};
