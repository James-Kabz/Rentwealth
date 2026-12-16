<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE collection_blocks (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    reason_code text NOT NULL CHECK (reason_code IN ('verification_pending','verification_revoked','merchant_restricted','payout_changed','provider_outage','platform_error')),
    reason text NOT NULL,
    starts_at timestamptz NOT NULL,
    ends_at timestamptz,
    recorded_by_user_id uuid NOT NULL,
    source_verification_application_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (ends_at IS NULL OR ends_at > starts_at)
);

COMMENT ON TABLE collection_blocks IS 'Administrative/provider collection pauses. Preserve receipts and prevent tenant score penalties in overlapping periods.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE collection_blocks');
    }
};
