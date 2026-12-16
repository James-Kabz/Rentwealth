from pathlib import Path
from html import escape
from collections import Counter
import hashlib, json
from model import TABLES, MODULES, reference_columns, reference_is_unique, validate_model

OUT=Path(__file__).parent
def ident(value):
    return value if len(value)<=60 else value[:48]+'_'+hashlib.sha256(value.encode()).hexdigest()[:10]
def refs():
    for t in TABLES.values():
        for c in t.columns:
            if c.ref:yield t,c,*reference_columns(t,c)

def build():
    count,columns=validate_model()
    sql=['-- RentWealth production schema proposal, PostgreSQL 17+. Generated from model.py.',
         '-- Fresh database only. Never run over an existing production schema.',
         'BEGIN;', 'CREATE EXTENSION IF NOT EXISTS btree_gist;']
    for t in TABLES.values():
        defs=[]
        for c in t.columns:
            s=f'    {c.name} {c.sql_type}'
            if c.required:s+=' NOT NULL'
            if c.default is not None:s+=' DEFAULT '+c.default
            if c.pk:s+=' PRIMARY KEY'
            if c.unique:s+=' UNIQUE'
            if c.check:s+=' CHECK ('+c.check+')'
            defs.append(s)
        defs.extend('    UNIQUE ('+', '.join(u)+')' for u in dict.fromkeys(t.uniques))
        defs.extend('    CHECK ('+x+')' for x in t.checks)
        sql.append(f'CREATE TABLE {t.name} (\n'+',\n'.join(defs)+'\n);')
        desc=t.description.replace("'","''")
        sql.append(f"COMMENT ON TABLE {t.name} IS '{desc}';")
    foreign=[]
    for t,c,target,local,remote in refs():
        name=ident(f'fk_{t.name}_{c.name}')
        sql.append(f'ALTER TABLE {t.name} ADD CONSTRAINT {name} FOREIGN KEY ({", ".join(local)}) REFERENCES {target.name} ({", ".join(remote)}) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;')
        foreign.append({'table':t.name,'column':c.name,'target':target.name,'local_columns':local,'target_columns':remote})
    extra=[]
    for child in ['verification_evidence_documents','verification_checks','verification_decisions']:
        extra.append(f'ALTER TABLE {child} ADD CONSTRAINT fk_{child}_revision_case FOREIGN KEY (organization_id, verification_application_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, verification_application_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;')
    extra += [
      'ALTER TABLE verification_applications ADD CONSTRAINT fk_current_revision_case FOREIGN KEY (organization_id,id,current_revision_id) REFERENCES verification_evidence_revisions (organization_id,verification_application_id,id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED;',
      'CREATE UNIQUE INDEX ux_active_membership_role ON membership_roles (organization_id,membership_id,organization_role_id,access_scope,property_owner_id) NULLS NOT DISTINCT WHERE revoked_at IS NULL;',
    ]
    sql.extend(extra)
    for child in ['verification_evidence_documents','verification_checks','verification_decisions']:
        foreign.append({'table':child,'column':'revision_case','target':'verification_evidence_revisions','local_columns':['organization_id','verification_application_id','revision_id'],'target_columns':['organization_id','verification_application_id','id']})
    foreign.append({'table':'verification_applications','column':'current_revision_case','target':'verification_evidence_revisions','local_columns':['organization_id','id','current_revision_id'],'target_columns':['organization_id','verification_application_id','id']})
    # Index every foreign key unless an existing key already has the matching prefix.
    for t in TABLES.values():
        existing=[tuple(c.name for c in t.columns if c.pk)]+t.uniques+[(c.name,) for c in t.columns if c.unique]
        candidates=list(t.indexes)+[local for src,c,target,local,remote in refs() if src.name==t.name]
        for cols in candidates:
            if any(tuple(k[:len(cols)])==tuple(cols) for k in existing):continue
            sql.append(f'CREATE INDEX {ident("ix_"+t.name+"_"+"_".join(cols))} ON {t.name} ({", ".join(cols)});')
            existing.append(cols)
    sql.extend([
        "CREATE UNIQUE INDEX ux_current_subscription ON organization_subscriptions (organization_id) WHERE ended_at IS NULL;",
        "CREATE UNIQUE INDEX ux_canonical_credit_cycle ON credit_cycles (credit_account_id, period_start) WHERE superseded_at IS NULL;",
        "ALTER TABLE unit_assignments ADD CONSTRAINT no_overlapping_unit_assignments EXCLUDE USING gist (organization_id WITH =, unit_id WITH =, daterange(starts_on, ends_on, '[)') WITH &&) WHERE (status IN ('reserved','active','ended')) DEFERRABLE INITIALLY IMMEDIATE;",
        "ALTER TABLE lease_terms ADD CONSTRAINT no_overlapping_accepted_terms EXCLUDE USING gist (organization_id WITH =, lease_id WITH =, daterange(valid_from, valid_until, '[)') WITH &&) WHERE (accepted_at IS NOT NULL) DEFERRABLE INITIALLY IMMEDIATE;",
        "ALTER TABLE unit_rates ADD CONSTRAINT no_overlapping_unit_rates EXCLUDE USING gist (organization_id WITH =, unit_id WITH =, daterange(valid_from, valid_until, '[)') WITH &&) DEFERRABLE INITIALLY IMMEDIATE;",
        "ALTER TABLE lease_parties ADD CONSTRAINT no_duplicate_overlapping_lease_party EXCLUDE USING gist (organization_id WITH =, lease_id WITH =, tenant_profile_id WITH =, daterange(starts_on, ends_on, '[)') WITH &&) DEFERRABLE INITIALLY IMMEDIATE;",
        "ALTER TABLE property_ownerships ADD CONSTRAINT no_duplicate_overlapping_owner EXCLUDE USING gist (organization_id WITH =, property_id WITH =, property_owner_id WITH =, daterange(starts_on, ends_on, '[)') WITH &&) DEFERRABLE INITIALLY IMMEDIATE;",
        "CREATE UNIQUE INDEX ux_provider_refund_reference ON refunds(provider_account_id,provider_refund_reference) WHERE provider_refund_reference IS NOT NULL;",
        'COMMIT;'])
    (OUT/'01_schema.sql').write_text('\n\n'.join(sql)+'\n')

    dbml=['Project RentWealth {\n  database_type: \'PostgreSQL\'\n  Note: \'Generated canonical design. Import 01_schema.sql plus 02_invariants.sql for executable checks. All money is integer minor units.\'\n}\n']
    for t in TABLES.values():
        dbml.append(f'Table {t.name} {{')
        for c in t.columns:
            typ='"'+c.sql_type+'"' if any(x in c.sql_type for x in [' ','[',']']) else c.sql_type
            attrs=['pk'] if c.pk else []
            attrs.append('not null' if c.required else 'null')
            if c.unique:attrs.append('unique')
            if c.default is not None:attrs.append('default: `'+c.default+'`')
            note=[]
            if c.ref:note.append('FK -> '+c.ref)
            if c.check:note.append('CHECK '+c.check)
            if c.note:note.append(c.note)
            if note:attrs.append("note: '"+'; '.join(note).replace("'","\\'")+"'")
            dbml.append('  '+c.name+' '+typ+' ['+', '.join(attrs)+']')
        if t.uniques:
            dbml.append('  indexes {')
            for u in dict.fromkeys(t.uniques):dbml.append('    ('+', '.join(u)+') [unique]')
            dbml.append('  }')
        dbml.append("  Note: '"+t.description.replace("'","\\'")+"'\n}\n")
    for m,title in MODULES.items():
        dbml.append('TableGroup '+m+' {\n'+'\n'.join('  '+t.name for t in TABLES.values() if t.module==m)+'\n}\n')
    for t,c,target,local,remote in refs():
        a='('+', '.join(local)+')' if len(local)>1 else local[0]
        b='('+', '.join(remote)+')' if len(remote)>1 else remote[0]
        op='-' if reference_is_unique(t,local) else '>'
        dbml.append(f'Ref {ident("r_"+t.name+"_"+c.name)}: {t.name}.{a} {op} {target.name}.{b}')
    for fk in foreign:
        if fk['column'] in ('revision_case','current_revision_case'):
            dbml.append(f"Ref {ident('case_'+fk['table'])}: {fk['table']}.({', '.join(fk['local_columns'])}) > {fk['target']}.({', '.join(fk['target_columns'])})")
    (OUT/'rentwealth.dbml').write_text('\n'.join(dbml)+'\n')

    meta={'database':'PostgreSQL 17+','table_count':count,'column_count':columns,'modules':dict(MODULES),'tables':[],'foreign_keys':foreign}
    for t in TABLES.values():
        meta['tables'].append({'name':t.name,'module':t.module,'description':t.description,'workspace_scoped':t.org,'money':t.money,'append_only':t.immutable,
            'columns':[vars(c) for c in t.columns],'unique_keys':t.uniques,'checks':t.checks})
    (OUT/'schema-manifest.json').write_text(json.dumps(meta,indent=2)+'\n')
    html=['<!doctype html><html lang="en"><meta charset="utf-8"><title>RentWealth data dictionary</title><style>body{font:16px/1.55 system-ui;margin:32px auto;padding:0 24px;max-width:1100px;color:#132d24}a{color:#09684b}table{width:100%;border-collapse:collapse;margin:20px 0 40px}th,td{text-align:left;border-bottom:1px solid #ccd9d0;padding:9px;vertical-align:top}th{background:#e9f5ef}code{font-size:14px}h2{margin-top:50px}h3{scroll-margin-top:20px}nav{columns:3}small{color:#456254}</style>',f'<h1>RentWealth data dictionary</h1><p>{count} tables · {columns} columns · all foreign keys and nullability shown. Generated from model.py.</p><nav>']
    for t in TABLES.values():html.append(f'<div><a href="#{t.name}">{t.name}</a></div>')
    html.append('</nav>')
    for m,title in MODULES.items():
        html.append(f'<h2>{escape(title)}</h2>')
        for t in TABLES.values():
            if t.module!=m:continue
            html.append(f'<h3 id="{t.name}">{t.name}</h3><p>{escape(t.description)}</p><small>{"Workspace scoped. " if t.org else "Global / service-controlled. "}{"Append-only. " if t.immutable else ""}</small><table><tr><th>Column</th><th>Type</th><th>Required / keys</th><th>Rule / reference</th></tr>')
            for c in t.columns:
                flags=('PK ' if c.pk else '')+('UQ ' if c.unique else '')+('NOT NULL' if c.required else 'NULL')
                rule=''
                if c.ref:
                    target,local,remote=reference_columns(t,c)
                    rule=f'({", ".join(local)}) → {target.name} ({", ".join(remote)})'
                if c.check:rule+='; CHECK '+c.check
                if c.note:rule+='; '+c.note
                if c.default is not None:rule+='; DEFAULT '+c.default
                html.append(f'<tr><td><code>{c.name}</code></td><td>{escape(c.sql_type)}</td><td>{flags}</td><td>{escape(rule)}</td></tr>')
            html.append('</table>')
    (OUT/'data-dictionary.html').write_text('\n'.join(html))
    print(json.dumps({'tables':count,'columns':columns,'foreign_keys':len(foreign),'modules':dict(Counter(t.module for t in TABLES.values()))},indent=2))

if __name__=='__main__':build()
