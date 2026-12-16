<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE tenant_identities (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id uuid UNIQUE,
    public_tenant_number text NOT NULL UNIQUE,
    legal_name_ciphertext text NOT NULL,
    identity_fingerprint_hash text UNIQUE,
    residency_country_code char(2) NOT NULL,
    verification_status text NOT NULL DEFAULT 'unverified' CHECK (verification_status IN ('unverified','pending','verified','rejected','expired')),
    merged_into_identity_id uuid,
    merged_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (merged_into_identity_id IS NULL OR merged_into_identity_id <> id)
);

COMMENT ON TABLE tenant_identities IS 'Permanent, private tenant identity. Moving never replaces this ID.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE tenant_identities');
    }
};
