<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_review_access_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_review_case_id uuid NOT NULL,
    credit_account_id uuid NOT NULL,
    reviewer_admin_id uuid NOT NULL,
    approved_by_admin_id uuid NOT NULL,
    allowed_scopes text[] NOT NULL,
    purpose text NOT NULL,
    starts_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (expires_at > starts_at),
    CHECK (reviewer_admin_id <> approved_by_admin_id),
    CHECK (allowed_scopes <@ ARRAY['score_facts','rent_evidence']::text[] AND cardinality(allowed_scopes)>0)
);

COMMENT ON TABLE credit_review_access_grants IS 'Named credit reviewer, case, subject, minimal scopes, independent approval and expiry; not a super admin wildcard.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_review_access_grants');
    }
};
