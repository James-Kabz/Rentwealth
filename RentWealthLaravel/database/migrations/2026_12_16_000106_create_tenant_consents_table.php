<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE tenant_consents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    purpose text NOT NULL CHECK (purpose IN ('report_sharing','rental_screening','credit_assessment')),
    notice_version text NOT NULL,
    data_scope jsonb NOT NULL,
    granted_by_user_id uuid NOT NULL,
    granted_at timestamptz NOT NULL,
    expires_at timestamptz,
    revoked_at timestamptz,
    evidence_document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_recipient_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (expires_at IS NULL OR expires_at > granted_at)
);

COMMENT ON TABLE tenant_consents IS 'Versioned purpose, recipient, data scope and expiry; revocation is explicit and audited.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE tenant_consents');
    }
};
