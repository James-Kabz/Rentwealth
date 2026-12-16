<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE properties (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    name text NOT NULL,
    country_code char(2) NOT NULL,
    timezone text NOT NULL,
    address jsonb NOT NULL,
    management_started_on date NOT NULL,
    management_ended_on date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE properties IS 'A property keeps its country, local currency and timezone.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE properties');
    }
};
