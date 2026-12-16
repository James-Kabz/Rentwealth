<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE obligation_adjustments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_obligation_id uuid NOT NULL,
    credit_note_id uuid,
    signed_amount_minor bigint NOT NULL CHECK (signed_amount_minor <> 0),
    reason text NOT NULL,
    effective_at timestamptz NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE obligation_adjustments IS 'Signed append-only correction, with valid and recorded dates for reproducible scoring.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE obligation_adjustments');
    }
};
