<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE provider_webhook_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    provider_account_id uuid NOT NULL,
    provider_event_key text NOT NULL,
    event_type text NOT NULL,
    provider_reference text,
    payload_sha256 char(64) NOT NULL,
    payload_document_id uuid,
    signature_verified_at timestamptz,
    received_at timestamptz NOT NULL,
    processed_at timestamptz,
    processing_status text NOT NULL CHECK (processing_status IN ('received','verified','processed','rejected','failed')),
    last_error_code text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, provider_event_key),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE provider_webhook_events IS 'Verified provider inbox with duplicate guard and immutable evidence hash.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE provider_webhook_events');
    }
};
