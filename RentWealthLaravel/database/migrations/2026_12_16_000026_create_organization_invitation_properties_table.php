<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE organization_invitation_properties (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    organization_invitation_id uuid NOT NULL,
    property_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, organization_invitation_id, property_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_invitation_properties IS 'Pending staff invitation property scope copied only after authenticated, single-use acceptance.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE organization_invitation_properties');
    }
};
