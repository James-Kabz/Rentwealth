<?php

declare(strict_types=1);

use Illuminate\Contracts\Console\Kernel;
use Illuminate\Database\Eloquent\MassAssignmentException;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\DB;
use RentWealth\Casts\PostgresTextArray;
use RentWealth\Database\Seeders\ReferenceDataSeeder;
use RentWealth\Models\Country;
use RentWealth\Models\CreditAccount;
use RentWealth\Models\Lease;
use RentWealth\Models\CreditReviewAccessGrant;
use RentWealth\Models\Payment;
use RentWealth\Models\PaymentAllocation;
use RentWealth\Models\Property;
use RentWealth\Models\TenantProfile;
use RentWealth\Models\Unit;
use RentWealth\Models\UnitType;
use RentWealth\Models\User;
use RentWealth\Tenancy\OrganizationContext;
use RentWealth\Tenancy\WorkspaceSession;

require dirname(__DIR__).'/vendor/autoload.php';
$app = require dirname(__DIR__).'/bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();
if (app()->environment() !== 'testing' || ! str_ends_with((string) config('database.connections.pgsql.database'), '_test')) {
    throw new RuntimeException('Use APP_ENV=testing and a dedicated database ending in _test. Run migrations first.');
}

final class RollbackFixture extends RuntimeException {}
$results = [];
$ids = json_decode(file_get_contents(__DIR__.'/fixture-ids.json'), true, flags: JSON_THROW_ON_ERROR);
$map = json_decode(file_get_contents(dirname(__DIR__).'/docs/model-map.json'), true, flags: JSON_THROW_ON_ERROR);
$manifest = json_decode(file_get_contents(dirname(__DIR__).'/docs/schema-manifest.json'), true, flags: JSON_THROW_ON_ERROR);

function ensure(bool $condition, string $reason): void
{
    if (! $condition) { throw new RuntimeException($reason); }
}
function expectException(callable $callback, string $class): void
{
    try { $callback(); } catch (Throwable $e) {
        ensure($e instanceof $class, 'Unexpected exception: '.$e::class.' '.$e->getMessage());
        return;
    }
    throw new RuntimeException('Expected '.$class.' was not thrown.');
}
function testCase(string $name, Closure $callback): void
{
    global $results;
    try {
        $callback();
        $results[] = ['name' => $name, 'passed' => true];
        echo "PASS $name\n";
    } catch (Throwable $e) {
        $results[] = ['name' => $name, 'passed' => false, 'error' => $e->getMessage()];
        echo "FAIL $name: ".$e->getMessage()."\n";
    }
}
function workspaceFixture(Closure $callback): void
{
    global $ids;
    try {
        app(WorkspaceSession::class)->run($ids['org1'], $ids['user1'], function () use ($callback): void {
            DB::unprepared(file_get_contents(__DIR__.'/fixture.sql'));
            DB::statement('SET CONSTRAINTS ALL IMMEDIATE');
            DB::statement('SET CONSTRAINTS ALL DEFERRED');
            $callback();
            DB::statement('SET CONSTRAINTS ALL IMMEDIATE');
            throw new RollbackFixture;
        });
    } catch (RollbackFixture) { /* Synthetic fixture is always rolled back. */ }
}

testCase('all tables, ordered columns, native types and nullability match the design', function () use ($manifest, $map): void {
    $rows = DB::select("SELECT table_name,column_name,is_nullable,udt_name,character_maximum_length,numeric_precision,numeric_scale FROM information_schema.columns WHERE table_schema='public' ORDER BY table_name,ordinal_position");
    $columns = [];
    foreach ($rows as $row) { $columns[$row->table_name][] = $row; }
    $total = 0;
    foreach ($manifest['tables'] as $table) {
        $actual = $columns[$table['name']] ?? [];
        ensure(array_column($actual, 'column_name') === array_column($table['columns'], 'name'), 'Column mismatch: '.$table['name']);
        foreach ($table['columns'] as $n => $column) {
            $db = $actual[$n]; $type = $column['sql_type'];
            $expected = ['bigint'=>'int8','integer'=>'int4','smallint'=>'int2','boolean'=>'bool','text[]'=>'_text','numeric(4,1)'=>'numeric'][$type] ?? (str_starts_with($type,'char(') ? 'bpchar' : (str_starts_with($type,'varchar(') ? 'varchar' : $type));
            ensure($db->udt_name === $expected, 'Type mismatch: '.$table['name'].'.'.$column['name']);
            ensure(($db->is_nullable === 'NO') === $column['required'], 'Nullability mismatch: '.$table['name'].'.'.$column['name']);
        }
        $total += count($actual);
        $class = $map[$table['name']]['class_name']; $model = new $class;
        ensure($model->getTable() === $table['name'], 'Wrong Eloquent table.');
    }
    ensure($total === $manifest['column_count'], 'Application column count drift.');
});

testCase('every composite foreign key preserves tenant/currency boundaries and RESTRICT semantics', function () use ($manifest): void {
    $rows = DB::select("SELECT src.relname AS source,dst.relname AS target,c.condeferrable,c.confdeltype,
       (SELECT string_agg(a.attname,',' ORDER BY x.n) FROM unnest(c.conkey) WITH ORDINALITY x(num,n) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=x.num) AS local_keys,
       (SELECT string_agg(a.attname,',' ORDER BY x.n) FROM unnest(c.confkey) WITH ORDINALITY x(num,n) JOIN pg_attribute a ON a.attrelid=c.confrelid AND a.attnum=x.num) AS target_keys
       FROM pg_constraint c JOIN pg_class src ON src.oid=c.conrelid JOIN pg_class dst ON dst.oid=c.confrelid JOIN pg_namespace n ON n.oid=src.relnamespace WHERE c.contype='f' AND n.nspname='public'");
    ensure(count($rows) === count($manifest['foreign_keys']), 'Foreign key count mismatch.');
    $actual = [];
    foreach ($rows as $r) {
        ensure($r->condeferrable && $r->confdeltype === 'r', 'FK must be deferrable and ON DELETE RESTRICT.');
        $actual[] = implode('|', [$r->source,$r->target,$r->local_keys,$r->target_keys]);
    }
    $expected = array_map(fn ($f) => implode('|', [$f['table'],$f['target'],implode(',',$f['local_columns']),implode(',',$f['target_columns'])]), $manifest['foreign_keys']);
    sort($actual); sort($expected); ensure($actual === $expected, 'Composite FK definitions drifted.');
});

testCase('all generated Eloquent relationships instantiate and compile without method collisions', function () use ($map, $ids): void {
    app(OrganizationContext::class)->during($ids['org1'], $ids['user1'], function () use ($map): void {
        $base = new ReflectionClass(Illuminate\Database\Eloquent\Model::class); $count = 0;
        foreach ($map as $table => $meta) {
            $class = $meta['class_name']; $model = new $class;
            foreach ($meta['relationships'] as $r) {
                ensure(! $base->hasMethod($r['name']), 'Framework method collision: '.$table.'.'.$r['name']);
                $relation = $model->{$r['name']}();
                ensure($relation instanceof ('Illuminate\\Database\\Eloquent\\Relations\\'.$r['kind']), 'Incorrect relation type.');
                ensure($relation->getRelated()->getTable() === $r['target'], 'Incorrect relation target.');
                $relation->getQuery()->toSql();
                $count++;
            }
        }
        ensure($count === array_sum(array_map(fn ($v) => count($v['relationships']), $map)), 'Relationship count changed.');
    });
});

testCase('unguarded workspace reads fail before executing SQL', function (): void {
    expectException(fn () => Unit::query()->count(), LogicException::class);
});
testCase('models reject unvalidated mass assignment', function (): void {
    expectException(fn () => new Payment(['amount_minor'=>1,'organization_id'=>'untrusted']), MassAssignmentException::class);
});
testCase('country uses a string code key and database defaults load correctly', function (): void {
    $country = Country::findOrFail('KE');
    ensure($country->getKey() === 'KE' && ! $country->getIncrementing(), 'Incorrect reference primary key.');
    ensure((new User)->status === 'active', 'Missing Eloquent default.');
});
testCase('native text array preserves escaped strings, empty values and SQL NULL', function (): void {
    $model = new CreditReviewAccessGrant;
    $input = ['report:read','a,b','a"b','a\\b','','NULL',null,'scope {one}','日本語'];
    $model->allowed_scopes = $input;
    $raw = $model->getAttributes()['allowed_scopes'];
    $dbValue = DB::selectOne('SELECT ?::text[] AS value', [$raw])->value;
    $cast = new PostgresTextArray;
    ensure($cast->get($model, 'allowed_scopes', $dbValue, []) === $input, 'Native text[] roundtrip failed.');
    ensure($cast->get($model,'allowed_scopes','{}',[]) === [], 'Empty array failed.');
    expectException(fn () => $cast->set($model,'allowed_scopes',[['nested']],[]), InvalidArgumentException::class);
});
testCase('password uses password_hash and secrets are hidden from serialization', function (): void {
    $user = new User;
    $user->password_hash = 'synthetic-password';
    $user->mfa_secret_ref = 'not-a-real-secret';
    ensure(password_verify('synthetic-password', $user->getAuthPassword()), 'Password hash not generated.');
    ensure($user->getAuthPasswordName() === 'password_hash', 'Incorrect authentication column.');
    ensure(! array_key_exists('password_hash',$user->toArray()) && ! array_key_exists('mfa_secret_ref',$user->toArray()), 'Secret serialization leak.');
});

testCase('workspace creation assigns UUID and organization; eager relations resolve real rows', fn () => workspaceFixture(function () use ($ids): void {
    $type = new UnitType; $type->code = '2BR'; $type->name = 'Two bedroom'; $type->bedrooms = 2; $type->save();
    ensure($type->organization_id === $ids['org1'] && Illuminate\Support\Str::isUuid($type->id), 'Workspace/UUID not assigned.');
    $units = Unit::with(['property','unitType','currency'])->get();
    ensure($units->count() === 2 && $units[0]->property->name === 'Test property 1', 'Eager loading failed.');
    ensure($units[0]->currency->code === 'KES', 'Code-key relationship failed.');
    $lease = Lease::with('unitAssignments.unit')->findOrFail($ids['lease1']);
    ensure($lease->unitAssignments->first()->unit->id === $ids['unit1'], 'Nested lease relationship failed.');
}));
testCase('workspace scope prevents cross-landlord reads and ownership changes', fn () => workspaceFixture(function () use ($ids): void {
    ensure(Property::count() === 1 && TenantProfile::count() === 1, 'Organization query scope is missing.');
    ensure(TenantProfile::find($ids['tenant2']) === null, 'Cross-workspace row visible.');
    $unit = Unit::findOrFail($ids['unit1']); $unit->organization_id = $ids['org2'];
    expectException(fn () => $unit->save(), LogicException::class);
}));
testCase('money stays integer and dates retain explicit timezones and microseconds', fn () => workspaceFixture(function () use ($ids): void {
    $payment = Payment::findOrFail($ids['pay1']);
    ensure(is_int($payment->amount_minor) && $payment->amount_minor === 1000000, 'Money lost integer precision.');
    $large = new Payment; $large->amount_minor = '9007199254740993';
    ensure($large->amount_minor === 9007199254740993, 'Money passed through floating point.');
    ensure($payment->provider_paid_at instanceof \Carbon\CarbonImmutable, 'Payment date must be immutable.');
    $type = UnitType::findOrFail($ids['type1']);
    ensure($type->created_at instanceof \Carbon\CarbonImmutable, 'Immutable timestamps missing.');
    $user = User::findOrFail($ids['user1']);
    $user->last_login_at = new DateTimeImmutable('2026-12-15T08:20:30.123456+05:30');
    $user->save(); $user->refresh();
    ensure($user->last_login_at->utc()->format('Y-m-d H:i:s.u') === '2026-12-15 02:50:30.123456', 'Timestamp offset or microseconds lost.');
}));
testCase('append-only allocation model rejects edits before the database', fn () => workspaceFixture(function (): void {
    $a = new PaymentAllocation; $a->exists = true;
    $a->setRawAttributes(['id'=>'00000000-0000-4000-8000-000000000888','organization_id'=>app(OrganizationContext::class)->id(),'amount_minor'=>1],true);
    $a->amount_minor = 2;
    expectException(fn () => $a->save(), LogicException::class);
    expectException(fn () => $a->delete(), LogicException::class);
}));
testCase('runtime PostgreSQL RLS protects raw SQL and unscoped Eloquent queries', fn () => workspaceFixture(function () use ($ids): void {
    DB::statement('SET LOCAL ROLE rw_rental_app');
    ensure((int) DB::selectOne('SELECT count(*) AS n FROM tenant_profiles')->n === 1, 'Raw SQL bypassed workspace isolation.');
    ensure(TenantProfile::withoutGlobalScopes()->count() === 1, 'Removing Eloquent scope bypassed RLS.');
    ensure(DB::selectOne("SELECT has_table_privilege(current_user,'tenant_identities','SELECT') AS allowed")->allowed === false, 'Rental role can read private credit identity.');
    DB::statement('RESET ROLE');
}));
testCase('workspace session clears context and database settings after commit', function () use ($ids): void {
    app(WorkspaceSession::class)->run($ids['org1'],$ids['user1'],function () use ($ids): void {
        ensure(DB::selectOne('SELECT rw_current_org() AS id')->id === $ids['org1'], 'RLS setting not installed.');
    });
    ensure(! app(OrganizationContext::class)->active(), 'Container context leaked.');
    ensure(DB::selectOne('SELECT rw_current_org() AS id')->id === null, 'Transaction setting leaked.');
});
testCase('workspace session clears context after rollback and disallows changing actor/workspace', function () use ($ids): void {
    expectException(function () use ($ids): void {
        app(WorkspaceSession::class)->run($ids['org1'],$ids['user1'],fn () => throw new RuntimeException('synthetic failure'));
    }, RuntimeException::class);
    ensure(! app(OrganizationContext::class)->active() && DB::selectOne('SELECT rw_current_org() AS id')->id === null, 'Rollback context leaked.');
    app(WorkspaceSession::class)->run($ids['org1'],$ids['user1'], function () use ($ids): void {
        expectException(fn () => app(WorkspaceSession::class)->run($ids['org2'],$ids['user2'],fn () => null), LogicException::class);
        ensure(app(OrganizationContext::class)->id() === $ids['org1'], 'Nested attempt corrupted outer context.');
    });
});
testCase('workspace session refuses ambient transactions and invalid IDs', function () use ($ids): void {
    DB::beginTransaction();
    try { expectException(fn () => app(WorkspaceSession::class)->run($ids['org1'],$ids['user1'],fn () => null), LogicException::class); }
    finally { DB::rollBack(); }
    expectException(fn () => app(WorkspaceSession::class)->run('invalid',$ids['user1'],fn () => null), LogicException::class);
});
testCase('reference seeder is repeatable and never activates a payment market or credit policy', function (): void {
    $seeder = new ReferenceDataSeeder; $seeder->run(); $seeder->run();
    ensure(DB::table('payment_providers')->count() === 1, 'Provider duplicated.');
    ensure(DB::table('score_policy_versions')->where('status','<>','draft')->count() === 0, 'Policy unexpectedly activated.');
    ensure(DB::table('market_payment_capabilities')->where('status','<>','testing')->count() === 0, 'Market unexpectedly activated.');
});
testCase('repeat seeding leaves an existing non-draft policy and its rules untouched', function (): void {
    DB::beginTransaction();
    try {
        DB::table('score_policy_versions')->where('policy_code','RW_RENT_BEHAVIOR')->update(['status'=>'retired']);
        (new ReferenceDataSeeder)->run();
        ensure(DB::table('score_policy_versions')->where('policy_code','RW_RENT_BEHAVIOR')->value('status') === 'retired', 'Seeder replaced an existing policy.');
        ensure(DB::table('score_rules')->count() === 7, 'Seeder inserted or removed score rules.');
    } finally { DB::rollBack(); }
});

testCase('property permission helper binds actor and workspace and denies another user', fn () => workspaceFixture(function () use ($ids): void {
    $actor = User::findOrFail($ids['user1']); $property = Property::findOrFail(DB::table('properties')->where('organization_id',$ids['org1'])->value('id'));
    $permissions = app(\RentWealth\Authorization\PropertyPermissions::class);
    ensure($permissions->allows($actor,$property,'leases.manage'), 'Owner capability missing.');
    $other = User::findOrFail($ids['user2']);
    ensure(! $permissions->allows($other,$property,'leases.manage'), 'Another actor inherited workspace context.');
}));
testCase('score helper allows own identity and denies another subject or absent case grant', fn () => workspaceFixture(function () use ($ids): void {
    $actor = User::findOrFail($ids['user1']);
    $accounts = CreditAccount::orderBy('id')->get();
    $own = $accounts->first(fn ($a) => $a->tenantIdentity->user_id === $actor->getKey());
    $other = $accounts->first(fn ($a) => $a->tenantIdentity->user_id !== $actor->getKey());
    $permissions=app(\RentWealth\Authorization\TenantScorePermissions::class);
    ensure($permissions->owns($actor,$own) && ! $permissions->owns($actor,$other),'Score subject permission failed.');
    ensure(! $permissions->allowsCase($actor,$own->getKey(),(string) \Illuminate\Support\Str::uuid(),'score_facts'),'Missing case grant allowed access.');
}));
testCase('short signup bootstrap provisions six scoped templates idempotently', fn () => workspaceFixture(function () use ($ids): void {
    $bootstrap=app(\RentWealth\Authorization\WorkspaceRoleBootstrap::class);
    $bootstrap->provision(); $bootstrap->provision();
    ensure(DB::table('organization_roles')->where('organization_id',$ids['org1'])->count()===6,'Workspace templates duplicated.');
    ensure(! DB::table('platform_admins')->where('user_id',$ids['user1'])->exists(),'Workspace bootstrap created a platform administrator.');
}));

$report = [
    'framework' => Illuminate\Foundation\Application::VERSION,
    'php' => PHP_VERSION,
    'postgresql' => DB::selectOne('SHOW server_version')->server_version,
    'database' => config('database.connections.pgsql.database'),
    'passed' => count(array_filter($results, fn ($r) => $r['passed'])),
    'total' => count($results),
    'cases' => $results,
];
file_put_contents(__DIR__.'/laravel-validation.json', json_encode($report, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES)."\n");
echo $report['passed'].'/'.$report['total']." Laravel integration checks passed\n";
exit($report['passed'] === $report['total'] ? 0 : 1);
