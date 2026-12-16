<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE unit_assignments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_id uuid NOT NULL,
    unit_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('reserved','active','ended','cancelled')),
    starts_on date NOT NULL,
    ends_on date,
    reservation_expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE unit_assignments IS 'Half-open occupancy [start,end); database prevents overlapping reservations/occupancy.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE unit_assignments');
    }
};
