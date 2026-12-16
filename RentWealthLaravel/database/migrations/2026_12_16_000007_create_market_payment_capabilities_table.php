<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE market_payment_capabilities (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    provider_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    currency_code char(3) NOT NULL,
    channel text NOT NULL,
    status text NOT NULL DEFAULT 'disabled' CHECK (status IN ('disabled','testing','approved','suspended')),
    supports_refunds boolean NOT NULL DEFAULT false,
    supports_direct_settlement boolean NOT NULL DEFAULT false,
    approved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_id, country_code, currency_code, channel)
);

COMMENT ON TABLE market_payment_capabilities IS 'Approved provider-country-currency-channel combinations; no universal Paystack assumption.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE market_payment_capabilities');
    }
};
