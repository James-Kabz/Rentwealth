<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE refunds (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid,
    deposit_account_id uuid,
    provider_account_id uuid NOT NULL,
    provider_refund_reference text,
    idempotency_key text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    status text NOT NULL CHECK (status IN ('requested','approved','processing','succeeded','failed','cancelled')),
    reason text NOT NULL,
    approved_by_membership_id uuid,
    confirmed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, idempotency_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (num_nonnulls(payment_id, deposit_account_id) = 1),
    CHECK (status <> 'succeeded' OR confirmed_at IS NOT NULL)
);

COMMENT ON TABLE refunds IS 'Overpayment refund or deposit return; a deposit return does not undo paid-rent history.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE refunds');
    }
};
