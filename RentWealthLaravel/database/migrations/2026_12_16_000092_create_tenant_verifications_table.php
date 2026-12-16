<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE tenant_verifications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    verification_type text NOT NULL,
    evidence_document_id uuid NOT NULL,
    provider_reference text,
    status text NOT NULL CHECK (status IN ('pending','verified','rejected','expired')),
    reviewed_by_admin_id uuid,
    verified_at timestamptz,
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE tenant_verifications IS 'Private country-specific identity verification and expiry; no raw national ID fields.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE tenant_verifications');
    }
};
