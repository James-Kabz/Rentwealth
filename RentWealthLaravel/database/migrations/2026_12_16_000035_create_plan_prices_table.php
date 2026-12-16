<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE plan_prices (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    currency_code char(3) NOT NULL,
    plan_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    billing_interval text NOT NULL CHECK (billing_interval IN ('month','year')),
    amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
    valid_from timestamptz NOT NULL,
    valid_until timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id, currency_code),
    CHECK (valid_until IS NULL OR valid_until > valid_from)
);

COMMENT ON TABLE plan_prices IS 'Effective-dated plan prices in each market and currency.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE plan_prices');
    }
};
