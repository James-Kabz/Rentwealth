<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE notifications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_profile_id uuid,
    recipient_user_id uuid,
    template_id uuid NOT NULL,
    payment_obligation_id uuid,
    receipt_id uuid,
    scheduled_at timestamptz NOT NULL,
    deduplication_key text NOT NULL,
    status text NOT NULL CHECK (status IN ('queued','sent','failed','cancelled')),
    redacted_variables jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, deduplication_key),
    UNIQUE (organization_id, id),
    CHECK (num_nonnulls(tenant_profile_id,recipient_user_id) >= 1)
);

COMMENT ON TABLE notifications IS 'Reminders and receipts carry deduplication keys and point to source records.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE notifications');
    }
};
