<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verification_application_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid,
    from_status text,
    to_status text NOT NULL,
    actor_user_id uuid NOT NULL,
    reason text NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_application_events IS 'Append-only application state transitions, actors and evidence versions, inserted by database transition guard.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verification_application_events');
    }
};
