<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE report_recipients (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    display_name text NOT NULL,
    contact_ciphertext text,
    contact_hash char(64),
    verified_user_id uuid,
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE report_recipients IS 'Tenant-selected external report recipients; no lender account, products or underwriting records.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE report_recipients');
    }
};
