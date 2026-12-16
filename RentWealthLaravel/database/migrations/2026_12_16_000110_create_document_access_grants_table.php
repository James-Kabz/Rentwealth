<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE document_access_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    document_id uuid NOT NULL,
    grantee_user_id uuid,
    tenant_consent_id uuid,
    purpose text NOT NULL,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_recipient_id uuid,
    verification_application_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (num_nonnulls(grantee_user_id,report_recipient_id)=1)
);

COMMENT ON TABLE document_access_grants IS 'Private evidence disclosure grants; a file FK alone never authorizes reading its bytes.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE document_access_grants');
    }
};
