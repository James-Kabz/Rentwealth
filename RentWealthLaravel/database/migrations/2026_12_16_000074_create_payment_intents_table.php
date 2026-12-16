<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payment_intents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    invoice_id uuid,
    collection_reference_id uuid,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    idempotency_key text NOT NULL,
    provider_reference text,
    channel text NOT NULL,
    status text NOT NULL CHECK (status IN ('initiated','pending','confirmed','failed','expired')),
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    property_id uuid NOT NULL,
    market_payment_capability_id uuid NOT NULL,
    payout_route_id uuid NOT NULL,
    retry_of_intent_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, idempotency_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (retry_of_intent_id IS NULL OR retry_of_intent_id <> id)
);

COMMENT ON TABLE payment_intents IS 'Idempotent initiated collection; not evidence that money arrived.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payment_intents');
    }
};
