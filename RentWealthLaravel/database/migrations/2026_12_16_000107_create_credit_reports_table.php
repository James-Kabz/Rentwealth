<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_reports (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    score_snapshot_id uuid NOT NULL,
    report_number text NOT NULL UNIQUE,
    report_digest char(64) NOT NULL,
    artifact_document_id uuid NOT NULL,
    issued_at timestamptz NOT NULL,
    valid_until timestamptz NOT NULL,
    supersedes_report_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (valid_until > issued_at)
);

COMMENT ON TABLE credit_reports IS 'Immutable report snapshot, including policy identity and corrected/superseded report linkage.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_reports');
    }
};
