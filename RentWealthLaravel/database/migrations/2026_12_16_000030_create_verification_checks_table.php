<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verification_checks (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    check_type text NOT NULL CHECK (check_type IN ('identity','company_representation','property_ownership','management_authority')),
    result text NOT NULL CHECK (result IN ('passed','failed','inconclusive')),
    method text NOT NULL,
    source_reference_ciphertext text,
    evidence_document_id uuid,
    performed_by_admin_id uuid NOT NULL,
    performed_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_checks IS 'Independent reviewer checks with provenance. Uploaded deeds alone do not establish authority.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verification_checks');
    }
};
