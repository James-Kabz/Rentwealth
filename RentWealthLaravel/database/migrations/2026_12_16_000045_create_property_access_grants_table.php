<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE property_access_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    granted_by_membership_id uuid NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    membership_role_id uuid NOT NULL,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, property_id, membership_role_id),
    CHECK (expires_at IS NULL OR expires_at > starts_at)
);

COMMENT ON TABLE property_access_grants IS 'Membership access narrowed to named properties and capability.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE property_access_grants');
    }
};
