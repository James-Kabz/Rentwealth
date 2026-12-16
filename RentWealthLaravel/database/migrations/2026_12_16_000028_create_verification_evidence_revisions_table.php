<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verification_evidence_revisions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    submitted_by_user_id uuid NOT NULL,
    submitted_at timestamptz NOT NULL,
    payload_digest char(64) NOT NULL,
    applicant_snapshot jsonb NOT NULL,
    property_reference_ciphertext text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, verification_application_id, version),
    UNIQUE (organization_id, verification_application_id, id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_evidence_revisions IS 'Immutable submitted evidence version. New information creates a new revision; source documents are never replaced.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verification_evidence_revisions');
    }
};
