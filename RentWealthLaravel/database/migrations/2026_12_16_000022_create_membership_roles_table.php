<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE membership_roles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    membership_id uuid NOT NULL,
    organization_role_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    access_scope text NOT NULL DEFAULT 'assigned_properties' CHECK (access_scope IN ('all_properties','assigned_properties','owned_properties')),
    property_owner_id uuid,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    revoked_at timestamptz,
    granted_by_membership_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (expires_at IS NULL OR expires_at > starts_at),
    CHECK ((access_scope='owned_properties')=(property_owner_id IS NOT NULL))
);

COMMENT ON TABLE membership_roles IS 'Multiple workspace roles per membership.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE membership_roles');
    }
};
