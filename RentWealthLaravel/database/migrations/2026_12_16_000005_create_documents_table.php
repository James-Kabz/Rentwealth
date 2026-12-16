<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE documents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid,
    tenant_identity_id uuid,
    uploaded_by_user_id uuid NOT NULL,
    storage_key text NOT NULL UNIQUE,
    sha256 char(64) NOT NULL,
    mime_type text NOT NULL,
    document_type text NOT NULL,
    encryption_key_ref text NOT NULL,
    retention_until date,
    deleted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE documents IS 'Encrypted private object reference; never public document URLs or raw IDs in logs.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE documents');
    }
};
