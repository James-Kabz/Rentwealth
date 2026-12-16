<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE property_owners (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    display_name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('person','company')),
    contact_document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE property_owners IS 'Actual owners represented by an agency; portal membership can be read-only.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE property_owners');
    }
};
