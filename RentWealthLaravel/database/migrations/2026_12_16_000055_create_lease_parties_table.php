<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE lease_parties (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    party_role text NOT NULL CHECK (party_role IN ('primary_tenant','co_tenant','guarantor')),
    rent_share_basis_points integer NOT NULL CHECK (rent_share_basis_points BETWEEN 0 AND 10000),
    starts_on date NOT NULL,
    ends_on date,
    accepted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on > starts_on),
    CHECK (party_role <> 'guarantor' OR rent_share_basis_points = 0)
);

COMMENT ON TABLE lease_parties IS 'Tenant, co-tenant or guarantor; explicit shares prevent duplicate full-rent scoring.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE lease_parties');
    }
};
