<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE countries (
    code char(2) NOT NULL PRIMARY KEY,
    name text NOT NULL,
    default_timezone text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE countries IS 'Country reference; market rules are not hard-coded to Kenya.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE countries');
    }
};
