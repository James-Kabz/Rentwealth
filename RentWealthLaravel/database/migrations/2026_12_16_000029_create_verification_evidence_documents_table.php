<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verification_evidence_documents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    document_id uuid NOT NULL,
    evidence_kind text NOT NULL CHECK (evidence_kind IN ('identity','company_representation','ownership','management_mandate','independent_search','other')),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, revision_id, document_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_evidence_documents IS 'Private document links bound to an immutable evidence revision and declared evidence purpose.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verification_evidence_documents');
    }
};
