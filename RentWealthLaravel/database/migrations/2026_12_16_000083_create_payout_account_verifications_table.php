<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payout_account_verifications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    payout_account_id uuid NOT NULL,
    reviewed_by_admin_id uuid NOT NULL,
    beneficiary_digest char(64) NOT NULL,
    provider_reference text NOT NULL,
    status text NOT NULL CHECK (status IN ('verified','rejected','revoked')),
    verified_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (expires_at > verified_at)
);

COMMENT ON TABLE payout_account_verifications IS 'Independent payout-beneficiary checks; a change creates a new account/version requiring re-verification.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payout_account_verifications');
    }
};
