<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE lease_closeouts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    unit_transfer_id uuid,
    inspection_document_id uuid,
    status text NOT NULL CHECK (status IN ('draft','disputed','agreed','completed')),
    handover_on date NOT NULL,
    approved_by_membership_id uuid,
    tenant_accepted_at timestamptz,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE lease_closeouts IS 'Final statement, inspection and debt retention; end of lease does not mean debt deletion.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE lease_closeouts');
    }
};
