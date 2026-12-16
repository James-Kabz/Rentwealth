-- No rental runtime role may write independent platform review decisions/checks.
REVOKE INSERT,UPDATE ON verification_checks,verification_decisions,payout_account_verifications FROM rw_rental_app;
GRANT SELECT,INSERT ON verification_checks,verification_decisions,payout_account_verifications TO rw_platform_service;
GRANT SELECT,INSERT,UPDATE ON verification_applications TO rw_platform_service;
GRANT SELECT ON verification_evidence_revisions,verification_evidence_documents,verification_application_events TO rw_platform_service;
GRANT SELECT ON platform_admins,platform_roles,platform_admin_role_assignments,platform_role_permissions TO rw_platform_service;
GRANT SELECT,INSERT,UPDATE ON credit_review_cases,credit_review_access_grants TO rw_credit_service;
GRANT SELECT,INSERT ON credit_review_access_logs TO rw_credit_service;
GRANT SELECT ON report_recipients TO rw_credit_service;
GRANT SELECT,INSERT,UPDATE ON report_recipients TO rw_identity_service;
GRANT EXECUTE ON FUNCTION rw_can_property(uuid,uuid,uuid,text),rw_property_authorized(uuid,uuid) TO rw_rental_app,rw_credit_service,rw_platform_service;
GRANT EXECUTE ON FUNCTION rw_has_platform_permission(uuid,text),rw_can_review_credit(uuid,uuid,uuid,text) TO rw_platform_service,rw_credit_service;
-- Service roles are database credentials, not end-user role names. The HTTP layer
-- must bind authenticated actor IDs and call the scoped access helper on commands.
-- These RLS policies provide database row boundaries for core property resources.
DROP POLICY workspace_isolation ON properties;
CREATE POLICY workspace_isolation ON properties USING (properties.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),properties.organization_id,id,'properties.view'))
 WITH CHECK (properties.organization_id=rw_current_org() AND (rw_can_property(rw_current_user(),properties.organization_id,id,'properties.manage') OR rw_can_property(rw_current_user(),properties.organization_id,NULL,'properties.manage')));
DROP POLICY workspace_isolation ON units;
CREATE POLICY workspace_isolation ON units USING (units.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),units.organization_id,property_id,'properties.view'))
 WITH CHECK (units.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),units.organization_id,property_id,'properties.manage'));
DROP POLICY workspace_isolation ON leases;
CREATE POLICY workspace_isolation ON leases USING (leases.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),leases.organization_id,property_id,'tenants.view'))
 WITH CHECK (leases.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),leases.organization_id,property_id,'leases.manage'));
-- Mutation of role graphs requires workspace-wide team management.
DROP POLICY workspace_isolation ON organization_roles;
CREATE POLICY workspace_isolation ON organization_roles USING (organization_roles.organization_id=rw_current_org()) WITH CHECK (organization_roles.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),organization_roles.organization_id,NULL,'team.manage'));
DROP POLICY workspace_isolation ON role_permissions;
CREATE POLICY workspace_isolation ON role_permissions USING (role_permissions.organization_id=rw_current_org()) WITH CHECK (role_permissions.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),role_permissions.organization_id,NULL,'team.manage'));
DROP POLICY workspace_isolation ON membership_roles;
CREATE POLICY workspace_isolation ON membership_roles USING (membership_roles.organization_id=rw_current_org()) WITH CHECK (membership_roles.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),membership_roles.organization_id,NULL,'team.manage'));
DROP POLICY workspace_isolation ON property_access_grants;
CREATE POLICY workspace_isolation ON property_access_grants USING (property_access_grants.organization_id=rw_current_org()) WITH CHECK (property_access_grants.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),property_access_grants.organization_id,NULL,'team.manage'));
DROP POLICY workspace_isolation ON property_owner_memberships;
CREATE POLICY workspace_isolation ON property_owner_memberships USING (property_owner_memberships.organization_id=rw_current_org()) WITH CHECK (property_owner_memberships.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),property_owner_memberships.organization_id,NULL,'team.manage'));
DROP POLICY workspace_isolation ON organization_invitations;
CREATE POLICY workspace_isolation ON organization_invitations USING (organization_invitations.organization_id=rw_current_org()) WITH CHECK (organization_invitations.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),organization_invitations.organization_id,NULL,'team.manage'));
DROP POLICY workspace_isolation ON organization_invitation_properties;
CREATE POLICY workspace_isolation ON organization_invitation_properties USING (organization_invitation_properties.organization_id=rw_current_org()) WITH CHECK (organization_invitation_properties.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),organization_invitation_properties.organization_id,NULL,'team.manage'));

GRANT EXECUTE ON FUNCTION rw_has_platform_permission(uuid,text) TO rw_rental_app;
DROP POLICY workspace_isolation ON verification_applications;
CREATE POLICY workspace_isolation ON verification_applications USING (verification_applications.organization_id=rw_current_org() AND (applicant_user_id=rw_current_user() OR rw_has_platform_permission(rw_current_user(),'verification.review'))) WITH CHECK (verification_applications.organization_id=rw_current_org() AND (applicant_user_id=rw_current_user() OR rw_has_platform_permission(rw_current_user(),'verification.review')));
DROP POLICY workspace_isolation ON verification_evidence_revisions;
CREATE POLICY workspace_isolation ON verification_evidence_revisions USING (verification_evidence_revisions.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id)) WITH CHECK (verification_evidence_revisions.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id));
DROP POLICY workspace_isolation ON verification_evidence_documents;
CREATE POLICY workspace_isolation ON verification_evidence_documents USING (verification_evidence_documents.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id)) WITH CHECK (verification_evidence_documents.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id));
DROP POLICY workspace_isolation ON verification_checks;
CREATE POLICY workspace_isolation ON verification_checks USING (verification_checks.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id)) WITH CHECK (verification_checks.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id));
DROP POLICY workspace_isolation ON verification_decisions;
CREATE POLICY workspace_isolation ON verification_decisions USING (verification_decisions.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id)) WITH CHECK (verification_decisions.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id));
DROP POLICY workspace_isolation ON verification_application_events;
CREATE POLICY workspace_isolation ON verification_application_events USING (verification_application_events.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id)) WITH CHECK (verification_application_events.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM verification_applications a WHERE a.id=verification_application_id));
GRANT EXECUTE ON FUNCTION rw_is_tenant(uuid,uuid),rw_is_lease_tenant(uuid,uuid) TO rw_rental_app;
DROP POLICY workspace_isolation ON leases;
CREATE POLICY workspace_isolation ON leases USING (leases.organization_id=rw_current_org() AND (rw_can_property(rw_current_user(),leases.organization_id,property_id,'tenants.view') OR rw_is_lease_tenant(rw_current_user(),id))) WITH CHECK (leases.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),leases.organization_id,property_id,'leases.manage'));
DROP POLICY workspace_isolation ON payments;
CREATE POLICY workspace_isolation ON payments USING (payments.organization_id=rw_current_org() AND (rw_can_property(rw_current_user(),payments.organization_id,property_id,'payments.view') OR rw_is_tenant(rw_current_user(),tenant_profile_id))) WITH CHECK (payments.organization_id=rw_current_org() AND rw_can_property(rw_current_user(),payments.organization_id,property_id,'payments.reconcile'));
DROP POLICY workspace_isolation ON invoices;
CREATE POLICY workspace_isolation ON invoices USING (invoices.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM leases l WHERE l.id=lease_id AND (rw_can_property(rw_current_user(),invoices.organization_id,l.property_id,'payments.view') OR rw_can_property(rw_current_user(),invoices.organization_id,l.property_id,'invoices.manage') OR rw_is_tenant(rw_current_user(),tenant_profile_id)))) WITH CHECK (invoices.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM leases l WHERE l.id=lease_id AND rw_can_property(rw_current_user(),invoices.organization_id,l.property_id,'invoices.manage')));
DROP POLICY workspace_isolation ON invoice_lines;
CREATE POLICY workspace_isolation ON invoice_lines USING (invoice_lines.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM invoices i WHERE i.id=invoice_id)) WITH CHECK (invoice_lines.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM invoices i JOIN leases l ON l.id=i.lease_id WHERE i.id=invoice_id AND rw_can_property(rw_current_user(),invoice_lines.organization_id,l.property_id,'invoices.manage')));
DROP POLICY workspace_isolation ON payment_obligations;
CREATE POLICY workspace_isolation ON payment_obligations USING (payment_obligations.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM invoice_lines l WHERE l.id=invoice_line_id)) WITH CHECK (payment_obligations.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM invoice_lines x JOIN invoices i ON i.id=x.invoice_id JOIN leases l ON l.id=i.lease_id WHERE x.id=invoice_line_id AND rw_can_property(rw_current_user(),payment_obligations.organization_id,l.property_id,'invoices.manage')));
DROP POLICY workspace_isolation ON payment_allocations;
CREATE POLICY workspace_isolation ON payment_allocations USING (payment_allocations.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM payments p WHERE p.id=payment_id)) WITH CHECK (payment_allocations.organization_id=rw_current_org() AND EXISTS(SELECT 1 FROM payments p WHERE p.id=payment_id AND rw_can_property(rw_current_user(),payment_allocations.organization_id,p.property_id,'payments.reconcile')));

GRANT EXECUTE ON FUNCTION rw_bootstrap_workspace_roles(uuid,uuid) TO rw_rental_app;
-- Private scoring workers aggregate immutable evidence across source workspaces.
-- This database role is never assigned to general platform staff or end users.
CREATE POLICY credit_service_evidence ON credit_cycle_inputs TO rw_credit_service USING (true) WITH CHECK (true);
CREATE POLICY credit_service_evidence ON credit_input_payments TO rw_credit_service USING (true) WITH CHECK (true);
CREATE POLICY credit_service_evidence ON credit_cycle_exclusions TO rw_credit_service USING (true) WITH CHECK (true);
