<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE idempotency_keys (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    actor_user_id uuid NOT NULL,
    operation text NOT NULL,
    idempotency_key text NOT NULL,
    request_sha256 char(64) NOT NULL,
    status text NOT NULL CHECK (status IN ('processing','completed','failed')),
    response_document_id uuid,
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, actor_user_id, operation, idempotency_key),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE idempotency_keys IS 'API duplicate guard is scoped by workspace, actor and endpoint.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE idempotency_keys');
    }
};
