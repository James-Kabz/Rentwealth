<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE receipts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    receipt_number text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    issued_at timestamptz NOT NULL,
    artifact_document_id uuid,
    supersedes_receipt_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, receipt_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE receipts IS 'Immutable confirmed-payment receipts; correction references supersede rather than overwrite.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE receipts');
    }
};
