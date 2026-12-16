<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE maintenance_updates (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    maintenance_request_id uuid NOT NULL,
    author_user_id uuid NOT NULL,
    message text NOT NULL,
    document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE maintenance_updates IS 'Service history and evidence, never changes an agreed rent deadline implicitly.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE maintenance_updates');
    }
};
