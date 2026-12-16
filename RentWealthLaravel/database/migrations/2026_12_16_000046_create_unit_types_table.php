<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE unit_types (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    bedrooms smallint CHECK (bedrooms IS NULL OR bedrooms >= 0),
    bathrooms numeric(4,1) CHECK (bathrooms IS NULL OR bathrooms >= 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, code),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE unit_types IS 'Configurable studios, 1BR, 2BR, commercial and other setups.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE unit_types');
    }
};
