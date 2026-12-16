<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE platform_role_permissions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    platform_role_id uuid NOT NULL,
    permission_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (platform_role_id, permission_id)
);

COMMENT ON TABLE platform_role_permissions IS 'Internal platform capabilities, separate from workspace role assignment.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE platform_role_permissions');
    }
};
