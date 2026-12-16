"""Editable full-column Mermaid ERD from the canonical schema."""
from pathlib import Path
import re
from model import TABLES,reference_columns,reference_is_unique
out=['erDiagram','    %% All tables/columns; composite organization/currency and four case-scope FKs are detailed in SQL/DBML.']
for t in TABLES.values():
 out.append('    '+t.name+' {')
 for c in t.columns:
  typ=re.sub(r'[^a-zA-Z0-9_]','_',c.sql_type)
  keys=[]
  if c.pk:keys.append('PK')
  if c.ref:keys.append('FK')
  if c.unique:keys.append('UK')
  out.append('        '+typ+' '+c.name+(' '+','.join(keys) if keys else '')+' "'+('required' if c.required else 'nullable')+'"')
 out.append('    }')
for t in TABLES.values():
 for c in t.columns:
  if not c.ref:continue
  parent,local,remote=reference_columns(t,c)
  cardinality=('||' if c.required else '|o')+'--'+('o|' if reference_is_unique(t,local) else 'o{')
  out.append('    '+parent.name+' '+cardinality+' '+t.name+' : "'+c.name+'"')
Path(__file__).with_name('rentwealth-full-erd.mmd').write_text('\n'.join(out)+'\n')
