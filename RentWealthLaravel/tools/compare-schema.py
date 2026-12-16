"""Compare the migrated database with a separately loaded canonical scratch schema.

Both databases must end in _test. This command is read-only; provision the databases first.
"""
import argparse, json, subprocess, shutil, re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
for arg in ['socket', 'port', 'user', 'database', 'reference']:
    parser.add_argument('--'+arg, required=True)
parser.add_argument('--psql', default=shutil.which('psql') or '/opt/homebrew/opt/libpq/bin/psql')
args = parser.parse_args()
assert args.database.endswith('_test') and args.reference.endswith('_test'), 'Scratch databases only'
tables = list(json.loads((root/'docs/model-map.json').read_text()))
assert all(re.fullmatch('[a-z_]+', t) for t in tables)
names = ','.join("'"+t+"'" for t in tables)
sql = f"""
SELECT jsonb_build_object(
 'columns',(SELECT jsonb_agg(jsonb_build_array(c.relname,a.attnum,a.attname,format_type(a.atttypid,a.atttypmod),a.attnotnull,pg_get_expr(d.adbin,d.adrelid)) ORDER BY c.relname,a.attnum)
 FROM pg_attribute a JOIN pg_class c ON c.oid=a.attrelid JOIN pg_namespace n ON n.oid=c.relnamespace LEFT JOIN pg_attrdef d ON d.adrelid=c.oid AND d.adnum=a.attnum WHERE n.nspname='public' AND c.relname IN ({names}) AND a.attnum>0 AND NOT a.attisdropped),
 'constraints',(SELECT jsonb_agg(jsonb_build_array(c.relname,k.conname,k.contype,pg_get_constraintdef(k.oid,true),k.condeferrable,k.condeferred) ORDER BY c.relname,k.conname)
 FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relname IN ({names})),
 'indexes',(SELECT jsonb_agg(jsonb_build_array(tablename,indexname,indexdef) ORDER BY tablename,indexname) FROM pg_indexes WHERE schemaname='public' AND tablename IN ({names})),
 'triggers',(SELECT jsonb_agg(jsonb_build_array(c.relname,t.tgname,pg_get_triggerdef(t.oid,true)) ORDER BY c.relname,t.tgname)
 FROM pg_trigger t JOIN pg_class c ON c.oid=t.tgrelid JOIN pg_namespace n ON n.oid=c.relnamespace WHERE NOT t.tgisinternal AND n.nspname='public' AND c.relname IN ({names})),
 'policies',(SELECT jsonb_agg(jsonb_build_array(tablename,policyname,permissive,roles,cmd,qual,with_check) ORDER BY tablename,policyname) FROM pg_policies WHERE schemaname='public' AND tablename IN ({names})),
 'functions',(SELECT jsonb_agg(jsonb_build_array(p.proname,pg_get_functiondef(p.oid)) ORDER BY p.proname)
 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.proname LIKE 'rw_%'),
 'views',(SELECT jsonb_agg(jsonb_build_array(viewname,definition) ORDER BY viewname) FROM pg_views WHERE schemaname='public' AND viewname LIKE 'v_%'),
 'row_security',(SELECT jsonb_agg(jsonb_build_array(c.relname,c.relrowsecurity,c.relforcerowsecurity) ORDER BY c.relname)
 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relname IN ({names}))
);
"""

def snapshot(database):
    command = [args.psql,'-X','-A','-t','-h',args.socket,'-p',args.port,'-U',args.user,'-d',database,'-v','ON_ERROR_STOP=1','-c',sql]
    return json.loads(subprocess.run(command,check=True,capture_output=True,text=True).stdout)

actual, reference = snapshot(args.database), snapshot(args.reference)
checks = {k: {'matches':actual[k]==reference[k], 'items':len(actual[k])} for k in reference}
report = {'database':args.database,'reference':args.reference,'checks':checks,'all_match':all(v['matches'] for v in checks.values()),
          'intentional_difference':'PUBLIC privilege revokes are limited to RentWealth objects rather than the whole public schema; object definitions are unchanged.'}
(root/'docs/schema-parity.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
raise SystemExit(0 if report['all_match'] else 1)
