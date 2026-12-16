from pathlib import Path
from uuid import uuid5,NAMESPACE_URL
import json
OUT=Path(__file__).parent
WORKSPACE={
 'properties.view':'View authorized property details', 'properties.manage':'Edit properties and units',
 'tenants.view':'View lease-bound tenant records', 'leases.manage':'Issue invitations and manage leases',
 'payments.view':'Read authorized rent payments', 'payments.reconcile':'Match and reconcile confirmed payments',
 'invoices.manage':'Issue rent invoices and corrections', 'statements.view':'View authorized owner statements',
 'maintenance.manage':'Handle maintenance on assigned buildings', 'team.manage':'Invite and assign workspace staff',
 'settings.manage':'Edit workspace settings', 'payouts.manage':'Submit payout routing changes',
 'verification.submit':'Submit applicant and property-authority evidence',
}
PLATFORM={'workspaces.manage':'Oversee platform workspaces without private scores','verification.review':'Review ownership and identity evidence','platform.roles.manage':'Manage internal role assignments','credit.case.read':'Read tenant facts only through an approved review case','credit.case.authorize':'Independently authorize a bounded credit-review case'}
ALL=list(WORKSPACE)
TEMPLATES={
 'workspace_owner':dict(name='Landlord / workspace owner',scope='all_properties',permissions=ALL),
 'agency_admin':dict(name='Agency administrator',scope='all_properties',permissions=ALL),
 'property_manager':dict(name='Property manager',scope='assigned_properties',permissions=['properties.view','properties.manage','tenants.view','leases.manage','payments.view','invoices.manage','statements.view','maintenance.manage','verification.submit']),
 'accountant':dict(name='Accountant',scope='assigned_properties',permissions=['properties.view','payments.view','payments.reconcile','invoices.manage','statements.view']),
 'caretaker':dict(name='Caretaker',scope='assigned_properties',permissions=['properties.view','maintenance.manage']),
 'property_owner_viewer':dict(name='Represented property owner',scope='owned_properties',permissions=['properties.view','statements.view']),
}
PLATFORM_ROLES={'super_admin':['workspaces.manage','verification.review','platform.roles.manage'],'ownership_verifier':['verification.review'],'credit_reviewer':['credit.case.read'],'privacy_officer':['credit.case.authorize']}
def uid(v):return str(uuid5(NAMESPACE_URL,'rentwealth-r3:'+v))
def q(s):return "'"+s.replace("'","''")+"'"
def build():
 rows=[]
 for domain,values in [('workspace',WORKSPACE),('platform',PLATFORM)]:
  for code,description in values.items():rows.append(f"INSERT INTO permissions(id,code,description,domain) VALUES({q(uid(code))},{q(code)},{q(description)},{q(domain)}) ON CONFLICT(code) DO NOTHING;")
 for role,permissions in PLATFORM_ROLES.items():
  rows.append(f"INSERT INTO platform_roles(id,code,name) VALUES({q(uid(role))},{q(role)},{q(role.replace('_',' ').title())}) ON CONFLICT(code) DO NOTHING;")
  for code in permissions:rows.append(f"INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code={q(role)} AND p.code={q(code)} ON CONFLICT DO NOTHING;")
 (OUT/'05_role_templates.sql').write_text('-- Reference capability catalog only; no platform users or authority approvals are seeded.\n'+'\n'.join(rows)+'\n')
 (OUT/'role-templates.json').write_text(json.dumps(TEMPLATES,indent=2)+'\n')
 if __name__=='__main__':print('Generated capability catalog and six workspace role templates.')
build()
