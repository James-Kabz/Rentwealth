<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organization_settings (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    allocation_order text NOT NULL DEFAULT 'oldest_due_first' CHECK (allocation_order IN ('oldest_due_first','explicit')),
    timezone text NOT NULL,
    grace_days smallint NOT NULL DEFAULT 0 CHECK (grace_days BETWEEN 0 AND 31),
    receipt_prefix varchar(20) NOT NULL,
    preferences jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_settings IS 'Typed financial defaults plus nonfinancial UI preferences.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organization_settings');
    }
};
