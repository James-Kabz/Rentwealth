<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE notification_templates (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    code text NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    channel text NOT NULL CHECK (channel IN ('sms','email','whatsapp','push')),
    locale text NOT NULL,
    body_template text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (code, version, channel, locale)
);

COMMENT ON TABLE notification_templates IS 'Versioned channel/language content; no hardcoded Kenyan billing date.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE notification_templates');
    }
};
