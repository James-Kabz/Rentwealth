<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::unprepared(<<<'SQL'
CREATE TABLE payout_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    destination_type text NOT NULL CHECK (destination_type IN ('bank','mobile_money')),
    account_token_ciphertext text NOT NULL,
    display_last_four varchar(4),
    status text NOT NULL CHECK (status IN ('pending','verified','suspended','closed')),
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE payout_accounts IS 'Verified destination; account/token details are encrypted, not raw bank credentials.';
SQL);
    }

    public function down(): void
    {
        DB::statement('DROP TABLE payout_accounts');
    }
};
