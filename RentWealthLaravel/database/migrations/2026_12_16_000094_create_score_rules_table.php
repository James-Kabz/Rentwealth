<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE score_rules (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    score_policy_version_id uuid NOT NULL,
    rule_code text NOT NULL CHECK (rule_code IN ('full_on_time','plan_met','within_grace','late','arrears_carried','funded_no_reward','inactivity')),
    priority integer NOT NULL CHECK (priority > 0),
    points_delta integer NOT NULL,
    description text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (score_policy_version_id, rule_code),
    UNIQUE (score_policy_version_id, priority)
);

COMMENT ON TABLE score_rules IS 'One winning outcome per tenant month; all portions on time count as on-time rent.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE score_rules');
    }
};
