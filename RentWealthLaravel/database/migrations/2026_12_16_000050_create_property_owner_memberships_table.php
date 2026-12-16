<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE property_owner_memberships (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_owner_id uuid NOT NULL,
    membership_id uuid NOT NULL,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    revoked_at timestamptz,
    verified_by_membership_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, property_owner_id, membership_id),
    UNIQUE (organization_id, id),
    CHECK (expires_at IS NULL OR expires_at > starts_at)
);

COMMENT ON TABLE property_owner_memberships IS 'Verified owner representatives within an agency workspace; ownership alone is not login permission.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE property_owner_memberships');
    }
};
