<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE support_access_sessions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    support_ticket_id uuid NOT NULL,
    platform_admin_id uuid NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    scope jsonb NOT NULL,
    reason text NOT NULL,
    starts_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (expires_at > starts_at)
);

COMMENT ON TABLE support_access_sessions IS 'Approved, scoped, expiring support access; never an unlogged global bypass.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE support_access_sessions');
    }
};
