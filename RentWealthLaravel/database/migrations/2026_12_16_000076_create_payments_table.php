<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    property_id uuid,
    payment_intent_id uuid,
    collection_reference_id uuid,
    tenant_profile_id uuid,
    provider_reference text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    status text NOT NULL CHECK (status IN ('pending','confirmed','failed')),
    funding_source text NOT NULL CHECK (funding_source IN ('tenant','family','employer','lender','unknown')),
    provider_paid_at timestamptz,
    verified_at timestamptz,
    confirmation_event_id uuid,
    matched_by_membership_id uuid,
    match_reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, provider_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (status <> 'confirmed' OR (provider_paid_at IS NOT NULL AND verified_at IS NOT NULL))
);

COMMENT ON TABLE payments IS 'Observed cash movement; unmatched third-party payments may have no tenant until verified matching.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payments');
    }
};
