<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_disputes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    credit_cycle_id uuid,
    opened_by_user_id uuid NOT NULL,
    evidence_document_id uuid,
    reason text NOT NULL,
    status text NOT NULL CHECK (status IN ('open','investigating','resolved','rejected','withdrawn')),
    reviewed_by_admin_id uuid,
    resolution_document_id uuid,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_disputes IS 'Tenant challenge to scoring; reviewers correct evidence then replay the score stream.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_disputes');
    }
};
