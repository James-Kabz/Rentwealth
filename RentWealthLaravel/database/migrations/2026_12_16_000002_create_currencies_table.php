<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE currencies (
    code char(3) NOT NULL PRIMARY KEY,
    name text NOT NULL,
    minor_unit_exponent smallint NOT NULL CHECK (minor_unit_exponent BETWEEN 0 AND 4),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE currencies IS 'ISO currency and minor-unit exponent; all money uses integers.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE currencies');
    }
};
