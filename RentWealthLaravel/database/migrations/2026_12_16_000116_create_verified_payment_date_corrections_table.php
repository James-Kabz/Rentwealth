<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verified_payment_date_corrections (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    payment_id uuid NOT NULL,
    payment_dispute_id uuid NOT NULL,
    effective_paid_at timestamptz NOT NULL,
    evidence_document_id uuid NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verified_payment_date_corrections IS 'Append-only approved provider/bank timing evidence, replayable by credit engine.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verified_payment_date_corrections');
    }
};
