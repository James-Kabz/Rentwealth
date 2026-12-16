<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE collection_references (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    reference text NOT NULL,
    channel text NOT NULL,
    active_from timestamptz NOT NULL,
    retired_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE collection_references IS 'Permanent reference per lease assignment and tenant; never reassign old references.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE collection_references');
    }
};
