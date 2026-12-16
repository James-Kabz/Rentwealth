<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE report_share_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_report_id uuid NOT NULL,
    tenant_consent_id uuid NOT NULL,
    token_hash text NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_by_user_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_recipient_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE report_share_grants IS 'Hashed single report access token, consent-bound recipient, expiry and revocation.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE report_share_grants');
    }
};
