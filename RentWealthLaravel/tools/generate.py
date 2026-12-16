"""Generate reviewable Laravel sources from the approved canonical schema.

Usage: python3 tools/generate.py /path/to/RentWealth-database
Never run the SQL generators against an existing production database.
"""
from pathlib import Path
import sys, re, json, shutil, hashlib, collections

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(sys.argv[1]).resolve()
sys.path.insert(0, str(SOURCE))
from model import TABLES, reference_columns, reference_is_unique
# Unreleased baseline regeneration only. Historical baseline is archived.
for old in (ROOT/'database/migrations').glob('*.php'): old.unlink()
old_names=json.loads((ROOT/'docs/model-map.json').read_text()) if (ROOT/'docs/model-map.json').exists() else {}
for name,meta in old_names.items():
    if name not in TABLES:
        path=ROOT/'src/Models'/(meta['class_name'].split('\\')[-1]+'.php')
        if path.exists():path.unlink()

NAMES = json.loads((ROOT / 'tools/model-names.json').read_text())
for name in TABLES:
    if name not in NAMES:
        singular=name[:-3]+'y' if name.endswith('ies') else name[:-1] if name.endswith('s') else name
        NAMES[name]=[''.join(x.title() for x in singular.split('_')),name.split('_')[0]+''.join(x.title() for x in name.split('_')[1:])]
write_names={key:value for key,value in NAMES.items() if key in TABLES}
(ROOT/'tools/model-names.json').write_text(json.dumps(write_names,indent=2)+'\n')
for d in ['src/Models', 'database/migrations', 'database/sql', 'docs', 'tests/reference']:
    (ROOT / d).mkdir(parents=True, exist_ok=True)

def write(path, text):
    (ROOT / path).write_text(text.rstrip() + '\n')

def camel(s):
    parts = s.split('_')
    return parts[0] + ''.join(p.title() for p in parts[1:])

def studly(s):
    return ''.join(p[:1].upper()+p[1:] for p in s.split('_'))

def phpstr(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"

def migration(sequence, name, up, down):
    write(f'database/migrations/2026_12_16_{sequence:06}_{name}.php', f'''<?php

declare(strict_types=1);

use Illuminate\\Database\\Migrations\\Migration;
use Illuminate\\Support\\Facades\\DB;

return new class extends Migration
{{
    public function up(): void
    {{
{up}
    }}

    public function down(): void
    {{
{down}
    }}
}};
''')

def sql_call(s):
    return "        DB::unprepared(<<<'SQL'\n" + s.rstrip() + '\nSQL);'

def script_call(name):
    return f"        DB::unprepared(file_get_contents(__DIR__.'/../sql/{name}'));"

migration(0, 'require_postgresql_and_gist', '''        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException('RentWealth requires PostgreSQL 17+; SQLite/MySQL are not supported.');
        }
        $version = (int) DB::selectOne('SHOW server_version_num')->server_version_num;
        if ($version < 170000) {
            throw new RuntimeException('RentWealth requires PostgreSQL 17 or later.');
        }
        DB::statement('CREATE EXTENSION IF NOT EXISTS btree_gist');''',
        '        // Leave this potentially shared extension installed.')

schema = (SOURCE / '01_schema.sql').read_text()
for n, table in enumerate(TABLES.values(), 1):
    match = re.search(rf'CREATE TABLE {table.name} \(.*?\n\);', schema, re.S)
    assert match, table.name
    comment = f'COMMENT ON TABLE {table.name} IS '+"'"+table.description.replace("'", "''")+"';"
    migration(n, 'create_'+table.name+'_table', sql_call(match[0]+'\n\n'+comment),
              f"        DB::statement('DROP TABLE {table.name}');")

tail = schema[schema.index('ALTER TABLE '):]
tail = re.sub(r'\nCOMMIT;\s*$', '', tail).strip()
write('database/sql/constraints.up.sql', tail)
drops = []
for table, name in re.findall(r'ALTER TABLE (\w+) ADD CONSTRAINT (\w+)', tail):
    drops.append(f'ALTER TABLE {table} DROP CONSTRAINT {name};')
for name in re.findall(r'CREATE (?:UNIQUE )?INDEX (\w+)', tail):
    drops.append(f'DROP INDEX {name};')
write('database/sql/constraints.down.sql', '\n'.join(reversed(drops)))
migration(len(TABLES)+1, 'add_foreign_keys_indexes_and_exclusions', script_call('constraints.up.sql'), script_call('constraints.down.sql'))

def unwrapped(path):
    s = path.read_text()
    s = re.sub(r'^BEGIN;\s*', '', s, count=1, flags=re.M)
    return re.sub(r'\nCOMMIT;\s*$', '', s).strip()

invariants = unwrapped(SOURCE / '02_invariants.sql')
write('database/sql/invariants.up.sql', invariants)
functions = re.findall(r'CREATE FUNCTION (rw_\w+)\(', invariants)
table_names = ','.join("'"+x+"'" for x in TABLES)
function_names = ','.join("'"+x+"'" for x in functions)
write('database/sql/invariants.down.sql', f'''-- Only remove triggers/functions owned by this package. No CASCADE or schema drops.
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT t.tgname,c.relname FROM pg_trigger t
 JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace
 JOIN pg_proc p ON p.oid=t.tgfoid WHERE NOT t.tgisinternal AND n.nspname='public'
 AND c.relname IN ({table_names}) AND p.proname IN ({function_names})
 LOOP EXECUTE format('DROP TRIGGER %I ON public.%I',r.tgname,r.relname); END LOOP;
END $$;
DROP FUNCTION IF EXISTS rw_share_is_current(uuid,timestamptz);
DO $$ DECLARE r record; BEGIN
 FOR r IN SELECT p.proname,pg_get_function_identity_arguments(p.oid) AS args
 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
 WHERE n.nspname='public' AND p.proname IN ({function_names})
 LOOP EXECUTE format('DROP FUNCTION public.%I(%s)',r.proname,r.args); END LOOP;
END $$;''')
migration(len(TABLES)+2, 'install_financial_and_credit_invariants', script_call('invariants.up.sql'), script_call('invariants.down.sql'))

access = unwrapped(SOURCE / '03_views_and_access.sql')
# Original design targets a dedicated database. Narrow blanket revokes to package objects.
access = access.replace('REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;',
    'REVOKE ALL ON TABLE '+','.join(TABLES)+' FROM PUBLIC;')
function_signatures = [m[0]+'('+m[1]+')' for m in re.findall(
    r'CREATE FUNCTION (rw_\w+)\((.*?)\)\s*RETURNS', invariants+'\n'+access, re.S)]
access = access.replace('REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;',
    'REVOKE ALL ON FUNCTION '+','.join(function_signatures).replace(' DEFAULT CURRENT_TIMESTAMP','')+' FROM PUBLIC;')
write('database/sql/access.up.sql', access)
views = re.findall(r'CREATE VIEW (\w+)', access)
down = ['DROP VIEW '+v+';' for v in reversed(views)]
down += list(dict.fromkeys([f'DROP POLICY IF EXISTS {p} ON {t};' for p,t in re.findall(r'CREATE POLICY (\w+) ON (\w+)',access)]))
for t in re.findall(r'ALTER TABLE (\w+) ENABLE ROW LEVEL SECURITY',access):
    down += [f'ALTER TABLE {t} NO FORCE ROW LEVEL SECURITY;', f'ALTER TABLE {t} DISABLE ROW LEVEL SECURITY;']
down += [f'DROP TRIGGER {p} ON {t};' for p,t in re.findall(r'CREATE TRIGGER (\w+).*? ON (\w+) FOR EACH ROW',access)]
down += ['DROP FUNCTION rw_current_user();', 'DROP FUNCTION rw_current_org();',
         '-- Shared NOLOGIN runtime roles and group memberships intentionally remain.']
write('database/sql/access.down.sql', '\n'.join(down))
migration(len(TABLES)+3, 'install_workspace_security_and_balance_views', script_call('access.up.sql'), script_call('access.down.sql'))

# Only statement-terminating line endings; descriptions contain literal semicolons.
# Policy seed runs once as a unit; published policy triggers must never see retry inserts.
seed = unwrapped(SOURCE / '04_reference_seed.sql')
seed=seed.replace('INSERT INTO score_policy_versions', (SOURCE/'05_role_templates.sql').read_text()+'\nINSERT INTO score_policy_versions',1)
split = seed.index('INSERT INTO score_policy_versions')
reference_seed = re.sub(r'\);$', ') ON CONFLICT DO NOTHING;', seed[:split], flags=re.M)
write('database/sql/reference.seed.sql', reference_seed)
write('database/sql/demo_score_policy.seed.sql', seed[split:])

relations = {name: [] for name in TABLES}
for t in TABLES.values():
    for c in t.columns:
        if not c.ref:
            continue
        target = c.ref.split('.')[0]
        key = c.ref.split('.')[1] if '.' in c.ref else 'id'
        relname = camel(re.sub(r'_(id|code)$', '', c.name))
        relations[t.name].append(dict(name=relname,kind='BelongsTo',target=target,foreign_key=c.name,owner_key=key))
        _, local, _ = reference_columns(t, c)
        one = reference_is_unique(t,local)
        count = sum(bool(x.ref and x.ref.split('.')[0] == target) for x in t.columns)
        inverse = NAMES[t.name][1]
        if one: inverse = cls_name = NAMES[t.name][0][:1].lower()+NAMES[t.name][0][1:]
        if count > 1: inverse += 'Via'+studly(re.sub(r'_(id|code)$', '', c.name))
        relations[target].append(dict(name=inverse,kind='HasOne' if one else 'HasMany',target=t.name,foreign_key=c.name,owner_key=key))

all_meta = {}
for t in TABLES.values():
    cls = NAMES[t.name][0]
    rels = relations[t.name]
    names = [r['name'] for r in rels]
    assert len(names) == len(set(names)), (t.name,names)
    assert not set(names) & {c.name for c in t.columns}, (t.name,'attribute collision')
    imports = ['use RentWealth\\Models\\Concerns\\BelongsToOrganization;'] if t.org else []
    if t.immutable: imports += ['use RentWealth\\Models\\Concerns\\AppendOnly;']
    if t.name == 'users':
        imports += ['use Illuminate\\Foundation\\Auth\\User as Authenticatable;',
                    'use Illuminate\\Database\\Eloquent\\Concerns\\HasUuids;']
    imports += ['use Illuminate\\Database\\Eloquent\\Relations\\'+k+';' for k in sorted({r['kind'] for r in rels})]
    base = 'Authenticatable' if t.name == 'users' else ('ReferenceModel' if t.name in ('countries','currencies') else 'RentWealthModel')
    traits = (['HasUuids'] if t.name=='users' else []) + (['BelongsToOrganization'] if t.org else []) + (['AppendOnly'] if t.immutable else [])
    body = ('    use '+', '.join(traits)+';\n\n') if traits else ''
    body += f'    protected $table = {phpstr(t.name)};\n'
    if base == 'ReferenceModel': body += "    protected $primaryKey = 'code';\n"
    if t.name == 'users': body += "    public $incrementing = false;\n    protected $keyType = 'string';\n    protected $guarded = ['*'];\n    protected $dateFormat = 'Y-m-d H:i:s.uP';\n"
    if t.immutable: body += '    public const UPDATED_AT = null;\n'
    body += '\n'
    hidden = [c.name for c in t.columns if any(w in c.name for w in ['password_hash','token_hash','secret_hash','ciphertext','secret_ref','encryption_key_ref','identity_fingerprint_hash','storage_key','platform_merchant_key'])]
    if hidden: body += '    protected $hidden = ['+', '.join(phpstr(x) for x in hidden)+'];\n\n'
    casts = {}
    defaults = {}
    for c in t.columns:
        typ = c.sql_type
        cast = ('integer' if typ in ('integer','bigint','smallint') else 'boolean' if typ=='boolean' else 'array' if typ=='jsonb' else 'immutable_datetime' if typ=='timestamptz' else 'immutable_date' if typ=='date' else 'decimal:1' if typ=='numeric(4,1)' else '\\RentWealth\\Casts\\PostgresTextArray::class' if typ=='text[]' else None)
        if c.name=='password_hash': cast='hashed'
        if cast: casts[c.name]=cast
        if c.default and c.default not in ('gen_random_uuid()','CURRENT_TIMESTAMP'):
            if c.default=="'{}'::jsonb": defaults[c.name]=phpstr('{}')
            elif c.default.startswith("'"): defaults[c.name]=phpstr(c.default[1:-1])
            else: defaults[c.name]=c.default
    if defaults:
        body += '    protected $attributes = [\n'+''.join('        '+phpstr(k)+' => '+v+',\n' for k,v in defaults.items())+'    ];\n\n'
    if casts:
        body += '    protected function casts(): array\n    {\n        return [\n'+''.join('            '+phpstr(k)+' => '+(v if v.endswith('::class') else phpstr(v))+',\n' for k,v in casts.items())+'        ];\n    }\n\n'
    if t.name=='users':
        body += '''    public function getAuthPasswordName(): string
    {
        return 'password_hash';
    }

    public function getRememberTokenName(): string
    {
        return ''; // No remember-token column; use a separate audited token store.
    }

'''
    for r in rels:
        target_cls = NAMES[r['target']][0]
        kind = r['kind']; method = kind[0].lower()+kind[1:]
        body += f"    public function {r['name']}(): {kind}\n    {{\n        return $this->{method}({target_cls}::class, {phpstr(r['foreign_key'])}, {phpstr(r['owner_key'])});\n    }}\n\n"
    description = t.description.replace('*/','* /')
    write(f'src/Models/{cls}.php', '<?php\n\ndeclare(strict_types=1);\n\nnamespace RentWealth\\Models;\n\n'+'\n'.join(imports)+f'\n\n/** {description} */\nclass {cls} extends {base}\n{{\n'+body.rstrip()+'\n}\n')
    all_meta[t.name] = dict(class_name='RentWealth\\Models\\'+cls,organization_scoped=t.org,append_only=t.immutable,
        columns=[c.name for c in t.columns],relationships=rels)
write('docs/model-map.json', json.dumps(all_meta,indent=2))
shutil.copy2(SOURCE/'schema-manifest.json',ROOT/'docs/schema-manifest.json')
for name in ['model.py','schema_revision.py','validation_revision.py','validate_database.py','credit_reference.py']:
    shutil.copy2(SOURCE/name,ROOT/'tests/reference'/name)
from validate_database import fixture, uid
write('tests/fixture.sql', '-- Synthetic integration fixtures only; never seed into production.\n'+fixture())
write('tests/fixture-ids.json',json.dumps({x:uid(x) for x in ['org1','org2','user1','user2','tenant1','tenant2','unit1','type1','lease1','assignment1','pay1','ob1']},indent=2))
write('docs/source-checksums.json',json.dumps({p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [SOURCE/'model.py',*[SOURCE/f'{n}' for n in ['01_schema.sql','02_invariants.sql','03_views_and_access.sql','04_reference_seed.sql']]]},indent=2))
print(json.dumps(dict(tables=len(TABLES),migrations=len(TABLES)+4,relationships=sum(len(x) for x in relations.values()))))
