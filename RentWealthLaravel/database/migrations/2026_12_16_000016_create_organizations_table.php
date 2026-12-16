<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organizations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('individual_landlord','company','agency')),
    country_code char(2) NOT NULL,
    default_currency_code char(3) NOT NULL,
    timezone text NOT NULL,
    status text NOT NULL DEFAULT 'onboarding' CHECK (status IN ('onboarding','active','restricted','suspended','archived')),
    owner_user_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE organizations IS 'Landlord or agency workspace; billing state does not determine tenant behavior.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organizations');
    }
};
