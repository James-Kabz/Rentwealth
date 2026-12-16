<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE leases (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_number text NOT NULL,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','offered','accepted','active','ended','cancelled')),
    starts_on date NOT NULL,
    ends_on date,
    previous_lease_id uuid,
    accepted_document_id uuid,
    activated_at timestamptz,
    ended_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    property_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, lease_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (ends_on IS NULL OR ends_on > starts_on),
    CHECK (previous_lease_id IS NULL OR previous_lease_id <> id)
);

COMMENT ON TABLE leases IS 'Contract identity. Renewal creates a new term; transfer can create a linked replacement lease.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE leases');
    }
};
