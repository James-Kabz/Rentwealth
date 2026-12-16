CREATE FUNCTION rw_bootstrap_workspace_roles(org uuid,actor uuid) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE role_id uuid; member_id uuid;BEGIN
IF actor IS DISTINCT FROM NULLIF(current_setting('app.user_id',true),'')::uuid OR NOT EXISTS(SELECT 1 FROM organizations WHERE id=org AND owner_user_id=actor) THEN RAISE EXCEPTION 'Only the authenticated workspace creator may bootstrap its roles' USING ERRCODE='42501';END IF;
SELECT id INTO member_id FROM organization_memberships WHERE organization_id=org AND user_id=actor AND status='active';IF member_id IS NULL THEN RAISE EXCEPTION 'Active creator membership required' USING ERRCODE='23514';END IF;
INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,'workspace_owner','Landlord / workspace owner',true) ON CONFLICT(organization_id,code) DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='workspace_owner';
INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ('properties.view','properties.manage','tenants.view','leases.manage','payments.view','payments.reconcile','invoices.manage','statements.view','maintenance.manage','team.manage','settings.manage','payouts.manage','verification.submit') ON CONFLICT DO NOTHING;
INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,'agency_admin','Agency administrator',true) ON CONFLICT(organization_id,code) DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='agency_admin';
INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ('properties.view','properties.manage','tenants.view','leases.manage','payments.view','payments.reconcile','invoices.manage','statements.view','maintenance.manage','team.manage','settings.manage','payouts.manage','verification.submit') ON CONFLICT DO NOTHING;
INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,'property_manager','Property manager',true) ON CONFLICT(organization_id,code) DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='property_manager';
INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ('properties.view','properties.manage','tenants.view','leases.manage','payments.view','invoices.manage','statements.view','maintenance.manage','verification.submit') ON CONFLICT DO NOTHING;
INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,'accountant','Accountant',true) ON CONFLICT(organization_id,code) DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='accountant';
INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ('properties.view','payments.view','payments.reconcile','invoices.manage','statements.view') ON CONFLICT DO NOTHING;
INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,'caretaker','Caretaker',true) ON CONFLICT(organization_id,code) DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='caretaker';
INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ('properties.view','maintenance.manage') ON CONFLICT DO NOTHING;
INSERT INTO organization_roles(organization_id,code,name,is_system_template) VALUES(org,'property_owner_viewer','Represented property owner',true) ON CONFLICT(organization_id,code) DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='property_owner_viewer';
INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT org,role_id,id FROM permissions WHERE domain='workspace' AND code IN ('properties.view','statements.view') ON CONFLICT DO NOTHING;
SELECT id INTO role_id FROM organization_roles WHERE organization_id=org AND code='workspace_owner';
IF NOT EXISTS(SELECT 1 FROM membership_roles WHERE organization_id=org AND membership_id=member_id AND organization_role_id=role_id AND revoked_at IS NULL) THEN INSERT INTO membership_roles(organization_id,membership_id,organization_role_id,access_scope) VALUES(org,member_id,role_id,'all_properties');END IF;
END $$;
