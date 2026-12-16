<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE support_messages (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    support_ticket_id uuid NOT NULL,
    author_user_id uuid NOT NULL,
    body_ciphertext text NOT NULL,
    attachment_document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE support_messages IS 'Support conversation with explicitly identified author.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE support_messages');
    }
};
