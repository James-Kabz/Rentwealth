<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE property_ownerships (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    property_owner_id uuid NOT NULL,
    share_basis_points integer NOT NULL CHECK (share_basis_points BETWEEN 1 AND 10000),
    starts_on date NOT NULL,
    ends_on date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE property_ownerships IS 'Effective-dated ownership shares; total may not exceed 100%.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE property_ownerships');
    }
};
