<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_risk_flags (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    source_organization_id uuid,
    flag_code text NOT NULL,
    status text NOT NULL CHECK (status IN ('open','reviewing','cleared','confirmed')),
    evidence_document_id uuid,
    raised_by_admin_id uuid,
    resolved_by_admin_id uuid,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_risk_flags IS 'Time-bounded review holds for evidence inconsistencies or collusion; not a free-form score edit.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_risk_flags');
    }
};
