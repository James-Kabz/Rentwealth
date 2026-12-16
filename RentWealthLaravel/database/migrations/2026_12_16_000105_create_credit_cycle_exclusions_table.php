<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_cycle_exclusions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    credit_cycle_id uuid NOT NULL,
    collection_block_id uuid NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, credit_cycle_id, collection_block_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE credit_cycle_exclusions IS 'Immutable links from a score month to administrative payment blocks; excluded months produce no reward or penalty.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_cycle_exclusions');
    }
};
