<?php

declare(strict_types=1);

namespace RentWealth\Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

final class ReferenceDataSeeder extends Seeder
{
    public function run(): void
    {
        DB::transaction(function (): void {
            DB::select("SELECT pg_advisory_xact_lock(hashtext('rentwealth_reference_seed'))");
            DB::unprepared(file_get_contents(__DIR__.'/../sql/reference.seed.sql'));
            $exists = DB::table('score_policy_versions')
                ->where('id', '00000000-0000-4000-8000-000000000100')
                ->orWhere(fn ($q) => $q->where('policy_code', 'RW_RENT_BEHAVIOR')->where('version', 1))
                ->exists();
            if (! $exists) {
                DB::unprepared(file_get_contents(__DIR__.'/../sql/demo_score_policy.seed.sql'));
            }
        });
    }
}
