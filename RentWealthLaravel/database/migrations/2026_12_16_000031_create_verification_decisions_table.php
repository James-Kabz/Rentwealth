<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE verification_decisions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    reviewer_admin_id uuid NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('approved','needs_information','rejected','revoked','expired')),
    reason text NOT NULL CHECK (length(btrim(reason)) > 0),
    decided_at timestamptz NOT NULL,
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (outcome <> 'approved' OR (expires_at IS NOT NULL AND expires_at > decided_at))
);

COMMENT ON TABLE verification_decisions IS 'Immutable, reasoned decisions for one revision. Approval expiry and later revocation are explicit.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE verification_decisions');
    }
};
