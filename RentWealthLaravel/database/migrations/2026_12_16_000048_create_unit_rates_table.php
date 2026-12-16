<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE unit_rates (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    unit_id uuid NOT NULL,
    rent_minor bigint NOT NULL CHECK (rent_minor > 0),
    deposit_required_minor bigint NOT NULL CHECK (deposit_required_minor >= 0),
    valid_from date NOT NULL,
    valid_until date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (valid_until IS NULL OR valid_until > valid_from)
);

COMMENT ON TABLE unit_rates IS 'Effective-dated advertised rent; accepted lease terms remain immutable snapshots.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE unit_rates');
    }
};
