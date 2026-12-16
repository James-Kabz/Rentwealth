<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL UNIQUE,
    home_country_code char(2) NOT NULL,
    current_snapshot_id uuid,
    status text NOT NULL DEFAULT 'building' CHECK (status IN ('building','active','review','inactive','closed')),
    last_verified_activity_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_accounts IS 'Permanent portable score account. Current snapshot is a pointer to evidence, not an editable points total.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_accounts');
    }
};
