<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE users (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    email text UNIQUE,
    phone_e164 varchar(32) UNIQUE,
    password_hash text,
    display_name text NOT NULL,
    email_verified_at timestamptz,
    phone_verified_at timestamptz,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('invited','active','locked','closed')),
    mfa_secret_ref text,
    last_login_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (email IS NOT NULL OR phone_e164 IS NOT NULL)
);

COMMENT ON TABLE users IS 'Authentication identity; a user can join several organizations.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE users');
    }
};
