<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE tenant_profiles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_identity_id uuid NOT NULL,
    customer_number text NOT NULL,
    display_name text NOT NULL,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('invited','active','inactive','blocked')),
    identity_link_verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, tenant_identity_id),
    UNIQUE (organization_id, customer_number),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE tenant_profiles IS 'Landlord-local customer record linked to a portable tenant with verified onboarding.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE tenant_profiles');
    }
};
