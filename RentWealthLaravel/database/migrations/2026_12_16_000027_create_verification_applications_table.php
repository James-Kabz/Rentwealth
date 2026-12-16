<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verification_applications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    applicant_user_id uuid NOT NULL,
    kind text NOT NULL CHECK (kind IN ('applicant_identity','property_authority')),
    property_id uuid,
    management_agreement_id uuid,
    country_code char(2) NOT NULL,
    applicant_capacity text NOT NULL CHECK (applicant_capacity IN ('individual_owner','company_representative','authorized_manager')),
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','submitted','under_review','needs_information','approved','rejected','withdrawn','expired','revoked')),
    current_revision_id uuid,
    submitted_at timestamptz,
    assigned_reviewer_admin_id uuid,
    last_reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK ((kind='property_authority')=(property_id IS NOT NULL)),
    CHECK (applicant_capacity <> 'authorized_manager' OR kind <> 'property_authority' OR management_agreement_id IS NOT NULL)
);

COMMENT ON TABLE verification_applications IS 'Draft applicant case. Identity approval and property authority are separate applications; no automatic portfolio approval.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verification_applications');
    }
};
