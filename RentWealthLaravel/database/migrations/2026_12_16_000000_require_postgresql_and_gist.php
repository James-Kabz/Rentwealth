<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException('RentWealth requires PostgreSQL 17+; SQLite/MySQL are not supported.');
        }
        $version = (int) DB::selectOne('SHOW server_version_num')->server_version_num;
        if ($version < 170000) {
            throw new RuntimeException('RentWealth requires PostgreSQL 17 or later.');
        }
        DB::statement('CREATE EXTENSION IF NOT EXISTS btree_gist');
    }

    public function down(): void
    {
        // Leave this potentially shared extension installed.
    }
};
