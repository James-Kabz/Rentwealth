<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE provider_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    provider_id uuid NOT NULL,
    provider_account_reference text NOT NULL,
    country_code char(2) NOT NULL,
    credentials_secret_ref text NOT NULL,
    webhook_secret_ref text NOT NULL,
    status text NOT NULL CHECK (status IN ('pending','verified','suspended','closed')),
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_id, provider_account_reference),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE provider_accounts IS 'Landlord collection adapter; secret-manager references only.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE provider_accounts');
    }
};
