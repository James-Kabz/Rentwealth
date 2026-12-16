<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE credit_review_cases (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    credit_dispute_id uuid,
    credit_risk_flag_id uuid,
    purpose text NOT NULL,
    status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','under_review','resolved','closed')),
    opened_by_user_id uuid NOT NULL,
    opened_at timestamptz NOT NULL,
    closed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (num_nonnulls(credit_dispute_id,credit_risk_flag_id)=1)
);

COMMENT ON TABLE credit_review_cases IS 'Purpose-limited dispute or fraud review of one tenant account. General administration is insufficient.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE credit_review_cases');
    }
};
