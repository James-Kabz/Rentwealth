<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE property_payout_routes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    property_id uuid NOT NULL,
    property_owner_id uuid,
    payout_account_id uuid NOT NULL,
    share_basis_points integer NOT NULL CHECK (share_basis_points BETWEEN 1 AND 10000),
    starts_on date NOT NULL,
    ends_on date,
    approved_by_membership_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE property_payout_routes IS 'Approved owner/payout routing for an agency property; source funds are not pooled across unrelated owners.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE property_payout_routes');
    }
};
