<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organization_deletion_requests (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    requested_by_membership_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('requested','reviewing','blocked','approved','completed','cancelled')),
    financial_hold_reason text,
    retention_until date,
    reviewed_by_admin_id uuid,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_deletion_requests IS 'Reviewable account closure; financial/legal holds prevent indiscriminate deletion.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organization_deletion_requests');
    }
};
