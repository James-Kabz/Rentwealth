<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_review_access_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_review_access_grant_id uuid NOT NULL,
    actor_admin_id uuid NOT NULL,
    credit_account_id uuid NOT NULL,
    requested_scope text NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('allowed','denied')),
    request_id uuid NOT NULL,
    accessed_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_review_access_logs IS 'Immutable allowed/denied case access audit without copying personal score values into generic logs.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_review_access_logs');
    }
};
