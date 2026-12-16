<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE notification_attempts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    notification_id uuid NOT NULL,
    attempt integer NOT NULL CHECK (attempt > 0),
    provider_reference text,
    status text NOT NULL CHECK (status IN ('sent','delivered','failed')),
    error_code text,
    attempted_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, notification_id, attempt),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE notification_attempts IS 'Immutable delivery attempts/provider receipts; retries are observable.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE notification_attempts');
    }
};
