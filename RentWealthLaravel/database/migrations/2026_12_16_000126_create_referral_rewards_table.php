<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE referral_rewards (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    currency_code char(3) NOT NULL,
    referral_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
    approved_by_admin_id uuid,
    status text NOT NULL CHECK (status IN ('proposed','approved','paid','cancelled')),
    payment_reference text,
    paid_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id, currency_code)
);

COMMENT ON TABLE referral_rewards IS 'Approved reward accounting separate from tenant money.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE referral_rewards');
    }
};
