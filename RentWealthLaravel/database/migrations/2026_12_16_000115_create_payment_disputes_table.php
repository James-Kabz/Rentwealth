<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payment_disputes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    payment_id uuid,
    payment_obligation_id uuid,
    opened_by_user_id uuid NOT NULL,
    evidence_document_id uuid,
    reason text NOT NULL,
    status text NOT NULL CHECK (status IN ('open','investigating','resolved','rejected','withdrawn')),
    reviewed_by_membership_id uuid,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (num_nonnulls(payment_id,payment_obligation_id) >= 1)
);

COMMENT ON TABLE payment_disputes IS 'Payment/date disputes require evidence; submitting a dispute never edits paid dates.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payment_disputes');
    }
};
