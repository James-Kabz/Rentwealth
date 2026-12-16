<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE platform_audit_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    platform_admin_id uuid,
    organization_id uuid,
    support_access_session_id uuid,
    action text NOT NULL,
    subject_type text NOT NULL,
    subject_id uuid,
    request_id uuid NOT NULL,
    redacted_context jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE platform_audit_logs IS 'Append-only platform audit envelope; subject IDs are audit references, not ownership.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE platform_audit_logs');
    }
};
