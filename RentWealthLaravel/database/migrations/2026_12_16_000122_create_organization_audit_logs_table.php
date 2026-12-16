<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organization_audit_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    actor_user_id uuid,
    support_access_session_id uuid,
    action text NOT NULL,
    subject_type text NOT NULL,
    subject_id uuid,
    request_id uuid NOT NULL,
    redacted_context jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_audit_logs IS 'Append-only redacted activity envelope; entity IDs may refer to archived subjects.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organization_audit_logs');
    }
};
