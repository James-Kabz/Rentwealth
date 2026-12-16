<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE report_access_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    report_share_grant_id uuid NOT NULL,
    accessed_by_user_id uuid,
    accessed_at timestamptz NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('allowed','expired','revoked','denied')),
    request_id uuid NOT NULL,
    report_recipient_id uuid,
    ip_fingerprint_hash char(64),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE report_access_logs IS 'Immutable disclosure audit; evidence access does not grant bulk identity/profile access.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE report_access_logs');
    }
};
