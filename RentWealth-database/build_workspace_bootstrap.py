"""Audited first-workspace role provisioning; no wildcard platform or credit rights."""
from pathlib import Path
import json
OUT=Path(__file__).parent
templates=json.loads((OUT/'role-templates.json').read_text())
def q(v):return "'"+v.replace("'","''")+"'"
body=["CREATE FUNCTION rw_bootstrap_workspace_roles(org uuid,actor uuid) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$", "DECLARE role_id uuid; member_id uuid;BEGIN", "IF actor IS DISTINCT FROM NULLIF(current_setting('app.user_id',true),'')::uuid OR NOT EXISTS(SELECT 1 FROM organizations WHERE id=org AND owner_user_id=actor) THEN RAISE EXCEPTION 'Only the authenticated workspace creator may bootstrap its roles' USING ERRCODE='42501';END IF;", "SELECT id INTO member_id FROM organization_memberships WHERE organization_id=org AND user_id=actor AND status='active';IF member_id IS NULL THEN RAISE EXCEPTION 'Active creator membership required' USING ERRCODE='23514';END IF;"]
for code,t in templates.items():
 body+=[f"INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,{q(code)},{q(t['name'])},true) ON CONFLICT(organization_id,code) DO NOTHING;", f"SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code={q(code)};", f"INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ({','.join(map(q,t['permissions']))}) ON CONFLICT DO NOTHING;"]
body += ["SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='workspace_owner';", "IF NOT EXISTS(SELECT 1 FROM membership_roles WHERE organization_id=org AND membership_id=member_id AND organization_role_id=role_id AND revoked_at IS NULL) THEN INSERT INTO membership_roles(organization_id,membership_id,organization_role_id,access_scope) VALUES(org,member_id,role_id,'all_properties');END IF;", "END $$;"]
(OUT/'workspace_bootstrap.sql').write_text('\n'.join(body)+'\n')
