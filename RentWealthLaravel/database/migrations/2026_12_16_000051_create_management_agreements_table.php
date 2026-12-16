<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE management_agreements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    property_owner_id uuid NOT NULL,
    agreement_reference text NOT NULL,
    mandate_document_id uuid NOT NULL,
    starts_on date NOT NULL,
    ends_on date,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','submitted','active','expired','revoked','ended')),
    verified_by_admin_id uuid,
    verified_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, agreement_reference),
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE management_agreements IS 'Owner authorisation to manage a particular property, with effective dates and authority evidence.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE management_agreements');
    }
};
