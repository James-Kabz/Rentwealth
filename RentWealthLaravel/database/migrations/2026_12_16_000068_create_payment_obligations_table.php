<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payment_obligations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    invoice_line_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    installment_milestone_id uuid,
    due_at timestamptz NOT NULL,
    grace_ends_at timestamptz NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    credit_eligible boolean NOT NULL DEFAULT false,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','void')),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (grace_ends_at >= due_at)
);

COMMENT ON TABLE payment_obligations IS 'Scorable amount due per milestone and debtor; unpaid portions age even with no payment.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payment_obligations');
    }
};
