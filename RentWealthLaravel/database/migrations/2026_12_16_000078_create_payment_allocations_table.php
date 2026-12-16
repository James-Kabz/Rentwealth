<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payment_allocations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid NOT NULL,
    payment_obligation_id uuid NOT NULL,
    unit_transfer_id uuid,
    entry_type text NOT NULL CHECK (entry_type IN ('apply','release')),
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    reverses_allocation_id uuid,
    allocation_key text NOT NULL,
    effective_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, allocation_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK ((entry_type = 'apply' AND reverses_allocation_id IS NULL) OR (entry_type = 'release' AND reverses_allocation_id IS NOT NULL))
);

COMMENT ON TABLE payment_allocations IS 'Append-only apply/release entries; no payment or obligation can be overallocated.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payment_allocations');
    }
};
