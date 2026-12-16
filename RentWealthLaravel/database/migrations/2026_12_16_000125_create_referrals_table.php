<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE referrals (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    referrer_user_id uuid NOT NULL,
    referred_organization_id uuid NOT NULL UNIQUE,
    campaign_code text NOT NULL,
    status text NOT NULL CHECK (status IN ('submitted','verified','qualified','rejected')),
    qualified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE referrals IS 'Optional caretaker/block onboarding referrals; no automatic reward entitlement.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE referrals');
    }
};
