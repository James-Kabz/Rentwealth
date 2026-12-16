<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organization_invitations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    invited_email text,
    invited_phone text,
    organization_role_id uuid NOT NULL,
    invited_by_membership_id uuid NOT NULL,
    token_hash text NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL,
    accepted_by_user_id uuid,
    accepted_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    access_scope text NOT NULL DEFAULT 'assigned_properties' CHECK (access_scope IN ('all_properties','assigned_properties','owned_properties')),
    property_owner_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (invited_email IS NOT NULL OR invited_phone IS NOT NULL),
    CHECK ((access_scope='owned_properties')=(property_owner_id IS NOT NULL))
);

COMMENT ON TABLE organization_invitations IS 'Staff invitations with hashed, expiring, single-use tokens.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organization_invitations');
    }
};
