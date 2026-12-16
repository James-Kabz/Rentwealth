<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE units (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    property_id uuid NOT NULL,
    unit_type_id uuid NOT NULL,
    unit_number text NOT NULL,
    physical_status text NOT NULL DEFAULT 'ready' CHECK (physical_status IN ('ready','maintenance','retired')),
    floor_label text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, property_id, unit_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE units IS 'Physical inventory; occupancy derives from dated assignments and reservations.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE units');
    }
};
