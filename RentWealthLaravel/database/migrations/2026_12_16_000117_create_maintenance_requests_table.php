<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE maintenance_requests (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    assigned_membership_id uuid,
    subject text NOT NULL,
    description text NOT NULL,
    priority text NOT NULL CHECK (priority IN ('low','normal','high','urgent')),
    status text NOT NULL CHECK (status IN ('open','assigned','in_progress','resolved','closed')),
    resolved_at timestamptz,
    tenant_confirmed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE maintenance_requests IS 'Tenant service route attached to an assignment; independent of lender participation.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE maintenance_requests');
    }
};
