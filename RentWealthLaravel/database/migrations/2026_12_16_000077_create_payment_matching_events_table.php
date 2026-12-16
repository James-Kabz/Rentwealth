<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payment_matching_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    payment_id uuid NOT NULL,
    from_property_id uuid,
    to_property_id uuid NOT NULL,
    from_tenant_profile_id uuid,
    to_tenant_profile_id uuid NOT NULL,
    actor_membership_id uuid NOT NULL,
    evidence_document_id uuid,
    reason text NOT NULL,
    matched_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE payment_matching_events IS 'Immutable matching/reassignment audit for bad references and family/employer payers.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payment_matching_events');
    }
};
