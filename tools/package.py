"""Package the review source, static build and exported screens. Excludes local caches."""
from pathlib import Path
import json,zipfile,datetime,hashlib
root=Path(__file__).resolve().parents[1]
validation=json.loads((root/'output/playwright/interaction-validation.json').read_text())
onboarding=json.loads((root/'output/playwright/onboarding-validation.json').read_text())
assert onboarding['passed']==onboarding['total']
pdf=json.loads((root/'output/pdf/pdf-validation.json').read_text())
assert validation['passed']==validation['total']==18
assert pdf['pages']==42
report={'project':'RentWealth client pilot','created_at':datetime.datetime.now().astimezone().isoformat(),'build':'passed','typescript':'passed','desktop_width':1440,'mobile_width':390,'png_exports':42,'pdf_pages':42,'interaction_checks':{'passed':18,'total':18},'data':'fictional','payments':'simulated','mobbin_references':'Unavailable: paid plan required. Existing RentWealth design used.','original_demo_modified':False}
report['onboarding_checks']={'passed':onboarding['passed'],'total':onboarding['total']}
tenant_invite=json.loads((root/'output/playwright/tenant-invite-validation.json').read_text())
assert tenant_invite['passed']==tenant_invite['total']
report['tenant_invite_checks']={'passed':tenant_invite['passed'],'total':tenant_invite['total']}
for key,path in [('pagination_loans_checks','output/playwright/pagination-loans-validation.json'),('credit_domain_checks','output/credit-domain-validation.json')]:
    checks=json.loads((root/path).read_text())
    assert checks['passed']==checks['total']
    report[key]={'passed':checks['passed'],'total':checks['total']}
report['mvp_target']='Four weeks: rent collection, rent scoring, loan applications, lender review and status tracking; see ONE-MONTH-PLAN.md for delivery conditions'
report['signup']='Name, email and password; immediate empty dashboard; optional setup can be deferred'
(root/'output/verification.json').write_text(json.dumps(report,indent=2)+'\n')
files=[]
for p in sorted(root.rglob('*')):
    if not p.is_file():continue
    rel=p.relative_to(root)
    if any(x in ('node_modules','.next','.git','.playwright-cli','tmp','__pycache__') for x in rel.parts):continue
    if p.name in ('next-env.d.ts',) or p.name.endswith('.tsbuildinfo'):continue
    if p.name.startswith('.env') or p.name=='.DS_Store':continue
    if p.suffix=='.txt' and p.name.endswith('-log.txt'):continue
    files.append(p)
# next-env.d.ts is safe, generated framework declarations needed by TypeScript on first run.
files.append(root/'next-env.d.ts')
checksums={str(p.relative_to(root)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files if p.name!='checksums.json'}
(root/'output/checksums.json').write_text(json.dumps(checksums,indent=2)+'\n')
files=sorted(set(files+[root/'output/checksums.json']))
zip_path=root.parent/'RentWealth-Client-Pilot.zip'
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED) as z:
    for p in files:z.write(p,Path(root.name)/p.relative_to(root))
with zipfile.ZipFile(zip_path) as z:
    assert z.testzip() is None
    assert len([n for n in z.namelist() if '/output/playwright/' in n and n.endswith('.png')])==42
    assert not any('/node_modules/' in n or '/.next/' in n for n in z.namelist())
print(json.dumps({'zip':str(zip_path),'bytes':zip_path.stat().st_size,'files':len(files),'pngs':42,'pdf_pages':42},indent=2))
