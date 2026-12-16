<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE platform_admin_role_assignments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    platform_admin_id uuid NOT NULL,
    platform_role_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    revoked_at timestamptz,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (platform_admin_id, platform_role_id)
);

COMMENT ON TABLE platform_admin_role_assignments IS 'Many platform roles per administrator.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE platform_admin_role_assignments');
    }
};
