-- R3 authority and scoped-access invariants. Installed after the financial helpers.
CREATE FUNCTION rw_has_platform_permission(actor uuid, capability text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public,pg_temp AS $$
 SELECT EXISTS(SELECT 1 FROM platform_admins a JOIN users u ON u.id=a.user_id
 JOIN platform_admin_role_assignments ar ON ar.platform_admin_id=a.id
 JOIN platform_role_permissions rp ON rp.platform_role_id=ar.platform_role_id
 JOIN permissions p ON p.id=rp.permission_id
 WHERE a.user_id=actor AND a.status='active' AND u.status='active' AND p.domain='platform' AND p.code=capability
 AND ar.revoked_at IS NULL AND ar.starts_at<=CURRENT_TIMESTAMP AND (ar.expires_at IS NULL OR ar.expires_at>CURRENT_TIMESTAMP));
$$;
CREATE FUNCTION rw_can_property(actor uuid, org uuid, property uuid, capability text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public,pg_temp AS $$
 SELECT EXISTS(SELECT 1 FROM organization_memberships m JOIN users u ON u.id=m.user_id
 JOIN membership_roles mr ON mr.membership_id=m.id AND mr.organization_id=m.organization_id
 JOIN role_permissions rp ON rp.organization_role_id=mr.organization_role_id AND rp.organization_id=m.organization_id
 JOIN permissions p ON p.id=rp.permission_id
 WHERE m.organization_id=org AND m.user_id=actor AND m.status='active' AND u.status='active'
 AND p.domain='workspace' AND p.code=capability AND mr.revoked_at IS NULL AND mr.starts_at<=CURRENT_TIMESTAMP
 AND (mr.expires_at IS NULL OR mr.expires_at>CURRENT_TIMESTAMP)
 AND (property IS NULL AND mr.access_scope='all_properties' OR property IS NOT NULL AND EXISTS(SELECT 1 FROM properties x WHERE x.id=property AND x.organization_id=org) AND (
 mr.access_scope='all_properties' OR mr.access_scope='assigned_properties' AND EXISTS(
 SELECT 1 FROM property_access_grants g WHERE g.membership_role_id=mr.id AND g.organization_id=org AND g.property_id=property
 AND g.revoked_at IS NULL AND g.starts_at<=CURRENT_TIMESTAMP AND (g.expires_at IS NULL OR g.expires_at>CURRENT_TIMESTAMP))
 OR mr.access_scope='owned_properties' AND EXISTS(SELECT 1 FROM property_owner_memberships om
 JOIN property_ownerships po ON po.property_owner_id=om.property_owner_id AND po.organization_id=om.organization_id
 WHERE om.membership_id=m.id AND om.property_owner_id=mr.property_owner_id AND om.organization_id=org AND po.property_id=property
 AND om.revoked_at IS NULL AND om.starts_at<=CURRENT_TIMESTAMP AND (om.expires_at IS NULL OR om.expires_at>CURRENT_TIMESTAMP)
 AND po.starts_on<=CURRENT_DATE AND (po.ends_on IS NULL OR po.ends_on>CURRENT_DATE)))));
$$;
CREATE FUNCTION rw_role_domain_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE domain text;
BEGIN
 SELECT p.domain INTO domain FROM permissions p WHERE id=NEW.permission_id;
 IF (TG_TABLE_NAME='role_permissions' AND domain<>'workspace') OR (TG_TABLE_NAME='platform_role_permissions' AND domain<>'platform') THEN
 RAISE EXCEPTION 'Platform and workspace permission domains cannot be mixed' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER permission_domain BEFORE INSERT OR UPDATE ON role_permissions FOR EACH ROW EXECUTE FUNCTION rw_role_domain_guard();
CREATE TRIGGER platform_permission_domain BEFORE INSERT OR UPDATE ON platform_role_permissions FOR EACH ROW EXECUTE FUNCTION rw_role_domain_guard();
CREATE FUNCTION rw_role_scope_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE role_code text;
BEGIN
 SELECT code INTO role_code FROM organization_roles WHERE id=NEW.organization_role_id;
 IF role_code='property_owner_viewer' AND NEW.access_scope<>'owned_properties' THEN RAISE EXCEPTION 'Owner viewers require owner-bound property scope' USING ERRCODE='23514'; END IF;
 IF role_code='caretaker' AND NEW.access_scope<>'assigned_properties' THEN RAISE EXCEPTION 'Caretakers require assigned-property scope' USING ERRCODE='23514'; END IF;
 IF NEW.access_scope='owned_properties' AND NOT EXISTS(SELECT 1 FROM property_owner_memberships b WHERE b.organization_id=NEW.organization_id AND b.property_owner_id=NEW.property_owner_id AND b.membership_id=NEW.membership_id AND b.revoked_at IS NULL) THEN
 RAISE EXCEPTION 'Owner-scoped roles require an explicit owner representative binding' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER member_role_scope BEFORE INSERT OR UPDATE ON membership_roles FOR EACH ROW EXECUTE FUNCTION rw_role_scope_guard();
CREATE FUNCTION rw_verification_revision_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE app verification_applications; reviewer uuid;
BEGIN
 SELECT * INTO app FROM verification_applications WHERE id=NEW.verification_application_id FOR UPDATE;
 IF TG_TABLE_NAME='verification_evidence_revisions' THEN
  IF app.status NOT IN ('draft','needs_information','rejected','withdrawn','expired') OR NEW.submitted_by_user_id<>app.applicant_user_id
   OR NEW.version<>COALESCE((SELECT MAX(version) FROM verification_evidence_revisions WHERE verification_application_id=app.id),0)+1 THEN
   RAISE EXCEPTION 'Evidence must be a new sequential applicant submission; submitted versions are immutable' USING ERRCODE='23514';END IF;
 ELSE
  SELECT user_id INTO reviewer FROM platform_admins WHERE id=(to_jsonb(NEW)->>CASE WHEN TG_TABLE_NAME='verification_checks' THEN 'performed_by_admin_id' ELSE 'reviewer_admin_id' END)::uuid;
  IF reviewer=app.applicant_user_id OR reviewer IS DISTINCT FROM NULLIF(current_setting('app.user_id',true),'')::uuid
   OR NOT rw_has_platform_permission(reviewer,'verification.review') THEN
   RAISE EXCEPTION 'Independent authorised reviewer required; no self-review or impersonation' USING ERRCODE='23514';END IF;
  IF NEW.revision_id IS DISTINCT FROM app.current_revision_id OR app.status NOT IN ('under_review','approved') THEN
   RAISE EXCEPTION 'Review must reference the current submitted revision' USING ERRCODE='23514';END IF;
  IF TG_TABLE_NAME='verification_decisions' AND to_jsonb(NEW)->>'outcome'='approved' THEN
   IF app.kind='applicant_identity' AND NOT EXISTS(SELECT 1 FROM verification_checks c WHERE c.revision_id=NEW.revision_id AND c.check_type='identity' AND c.result='passed') THEN
    RAISE EXCEPTION 'Independent identity check required' USING ERRCODE='23514';END IF;
   IF app.applicant_capacity='company_representative' AND NOT EXISTS(SELECT 1 FROM verification_checks c WHERE c.revision_id=NEW.revision_id AND c.check_type='company_representation' AND c.result='passed') THEN RAISE EXCEPTION 'Company representation check required' USING ERRCODE='23514';END IF;
   IF app.kind='property_authority' AND NOT EXISTS(SELECT 1 FROM verification_checks c WHERE c.revision_id=NEW.revision_id AND c.result='passed' AND c.check_type=CASE WHEN app.applicant_capacity='authorized_manager' THEN 'management_authority' ELSE 'property_ownership' END) THEN RAISE EXCEPTION 'Independent property ownership or management-authority check required' USING ERRCODE='23514';END IF;
   IF app.applicant_capacity='authorized_manager' AND app.kind='property_authority' AND NOT EXISTS(SELECT 1 FROM management_agreements a WHERE a.id=app.management_agreement_id AND a.property_id=app.property_id AND a.status='active' AND a.starts_on<=CURRENT_DATE AND (a.ends_on IS NULL OR a.ends_on>CURRENT_DATE) AND a.revoked_at IS NULL) THEN RAISE EXCEPTION 'Current verified owner management mandate required' USING ERRCODE='23514';END IF;
   IF EXISTS(SELECT 1 FROM verification_checks c WHERE c.revision_id=NEW.revision_id AND c.result<>'passed') THEN RAISE EXCEPTION 'Failed or inconclusive checks require a new evidence revision' USING ERRCODE='23514';END IF;
  END IF;
 END IF;RETURN NEW;
END $$;
CREATE TRIGGER revision_submission BEFORE INSERT ON verification_evidence_revisions FOR EACH ROW EXECUTE FUNCTION rw_verification_revision_guard();
CREATE TRIGGER independent_check BEFORE INSERT ON verification_checks FOR EACH ROW EXECUTE FUNCTION rw_verification_revision_guard();
CREATE TRIGGER independent_decision BEFORE INSERT ON verification_decisions FOR EACH ROW EXECUTE FUNCTION rw_verification_revision_guard();
CREATE FUNCTION rw_verification_transition() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE actor uuid:=NULLIF(current_setting('app.user_id',true),'')::uuid; is_applicant boolean;
BEGIN
 IF NEW.applicant_user_id<>OLD.applicant_user_id OR NEW.property_id IS DISTINCT FROM OLD.property_id OR NEW.organization_id<>OLD.organization_id OR NEW.kind<>OLD.kind THEN RAISE EXCEPTION 'Application identity and property scope cannot be reassigned' USING ERRCODE='23514';END IF;
 IF NEW.status=OLD.status THEN
  IF OLD.status NOT IN ('draft','needs_information','rejected','withdrawn','expired') AND (to_jsonb(NEW)-'updated_at')<>(to_jsonb(OLD)-'updated_at') THEN RAISE EXCEPTION 'Submitted application details are locked' USING ERRCODE='23514';END IF;
  RETURN NEW;
 END IF;
 is_applicant:=actor=OLD.applicant_user_id;
 IF NOT ((OLD.status IN ('draft','needs_information','rejected','withdrawn','expired') AND NEW.status='submitted') OR
 (OLD.status='submitted' AND NEW.status='under_review') OR
 (OLD.status='under_review' AND NEW.status IN ('approved','needs_information','rejected')) OR
 (OLD.status IN ('draft','submitted','needs_information','rejected') AND NEW.status='withdrawn') OR
 (OLD.status='approved' AND NEW.status IN ('revoked','expired'))) THEN RAISE EXCEPTION 'Invalid verification transition' USING ERRCODE='23514';END IF;
 IF NEW.status IN ('submitted','withdrawn') THEN
  IF NOT COALESCE(is_applicant,false) THEN RAISE EXCEPTION 'Only applicant can submit or withdraw' USING ERRCODE='23514';END IF;
  IF NEW.status='submitted' AND NEW.kind='property_authority' AND NOT rw_can_property(actor,NEW.organization_id,NEW.property_id,'verification.submit') THEN RAISE EXCEPTION 'Property verification submission requires current scoped authority to act for the workspace' USING ERRCODE='23514';END IF;
  IF NEW.status='submitted' AND (NEW.current_revision_id IS NULL OR NOT EXISTS(SELECT 1 FROM verification_evidence_revisions r JOIN verification_evidence_documents e ON e.revision_id=r.id WHERE r.id=NEW.current_revision_id AND r.verification_application_id=NEW.id AND r.submitted_by_user_id=actor)) THEN RAISE EXCEPTION 'Submission requires a versioned evidence pack' USING ERRCODE='23514';END IF;
 ELSE
  IF COALESCE(is_applicant,false) OR NOT rw_has_platform_permission(actor,'verification.review') OR NULLIF(btrim(NEW.last_reason),'') IS NULL THEN RAISE EXCEPTION 'Independent review and reason required' USING ERRCODE='23514';END IF;
  IF NEW.status<>'under_review' AND NOT EXISTS(SELECT 1 FROM verification_decisions d WHERE d.verification_application_id=NEW.id AND d.revision_id=NEW.current_revision_id AND d.outcome=NEW.status AND d.reason=NEW.last_reason AND d.reviewer_admin_id IN (SELECT id FROM platform_admins WHERE user_id=actor)) THEN RAISE EXCEPTION 'A recorded decision for this revision and reason is required' USING ERRCODE='23514';END IF;
 END IF;
 INSERT INTO verification_application_events(organization_id,verification_application_id,revision_id,from_status,to_status,actor_user_id,reason,occurred_at)
 VALUES(NEW.organization_id,NEW.id,NEW.current_revision_id,OLD.status,NEW.status,actor,COALESCE(NEW.last_reason,'Applicant state transition'),CURRENT_TIMESTAMP);
 RETURN NEW;
END $$;
CREATE TRIGGER verification_state BEFORE UPDATE ON verification_applications FOR EACH ROW EXECUTE FUNCTION rw_verification_transition();
CREATE FUNCTION rw_property_authorized(org uuid, property uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public,pg_temp AS $$
 SELECT EXISTS(SELECT 1 FROM verification_applications a JOIN verification_decisions d ON d.verification_application_id=a.id AND d.revision_id=a.current_revision_id
 WHERE a.organization_id=org AND a.property_id=property AND a.kind='property_authority' AND a.status='approved' AND d.outcome='approved' AND d.expires_at>CURRENT_TIMESTAMP
 AND NOT EXISTS(SELECT 1 FROM verification_decisions newer WHERE newer.verification_application_id=a.id AND newer.decided_at>d.decided_at)
 AND EXISTS(SELECT 1 FROM verification_applications i JOIN verification_decisions di ON di.verification_application_id=i.id AND di.revision_id=i.current_revision_id
 WHERE i.organization_id=org AND i.applicant_user_id=a.applicant_user_id AND i.kind='applicant_identity' AND i.status='approved' AND di.outcome='approved' AND di.expires_at>CURRENT_TIMESTAMP)
 AND (a.applicant_capacity<>'authorized_manager' OR EXISTS(SELECT 1 FROM management_agreements m WHERE m.id=a.management_agreement_id AND m.status='active' AND m.revoked_at IS NULL AND m.starts_on<=CURRENT_DATE AND (m.ends_on IS NULL OR m.ends_on>CURRENT_DATE))));
$$;
CREATE FUNCTION rw_lease_property_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM leases l JOIN units u ON u.id=NEW.unit_id WHERE l.id=NEW.lease_id AND l.property_id=u.property_id) THEN RAISE EXCEPTION 'Lease and assigned unit must belong to the same property' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER assignment_property BEFORE INSERT OR UPDATE ON unit_assignments FOR EACH ROW EXECUTE FUNCTION rw_lease_property_guard();
CREATE FUNCTION rw_invitation_authority_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE property uuid;
BEGIN
 SELECT property_id INTO property FROM leases WHERE id=NEW.lease_id;
 IF NOT rw_property_authorized(NEW.organization_id,property) THEN RAISE EXCEPTION 'Approved applicant identity and property authority required before issuing or accepting a tenant invitation' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER invite_authority BEFORE INSERT OR UPDATE OF accepted_at ON lease_invitations FOR EACH ROW EXECUTE FUNCTION rw_invitation_authority_guard();
CREATE FUNCTION rw_intent_authority_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NOT rw_property_authorized(NEW.organization_id,NEW.property_id) OR EXISTS(SELECT 1 FROM collection_blocks b WHERE b.organization_id=NEW.organization_id AND b.property_id=NEW.property_id AND b.starts_at<=CURRENT_TIMESTAMP AND (b.ends_at IS NULL OR b.ends_at>CURRENT_TIMESTAMP)) THEN RAISE EXCEPTION 'Collections blocked: property authority or administrative pause' USING ERRCODE='23514';END IF;
 IF NOT EXISTS(SELECT 1 FROM market_payment_capabilities c JOIN properties p ON p.id=NEW.property_id JOIN provider_accounts pa ON pa.id=NEW.provider_account_id WHERE c.id=NEW.market_payment_capability_id AND c.status='approved' AND c.country_code=p.country_code AND c.currency_code=NEW.currency_code AND c.channel=NEW.channel AND c.provider_id=pa.provider_id AND pa.status='verified' AND pa.organization_id=NEW.organization_id) THEN RAISE EXCEPTION 'Approved merchant-country-currency-channel required' USING ERRCODE='23514';END IF;
 IF NOT EXISTS(SELECT 1 FROM property_payout_routes r JOIN payout_accounts p ON p.id=r.payout_account_id JOIN payout_account_verifications v ON v.payout_account_id=p.id WHERE r.id=NEW.payout_route_id AND r.property_id=NEW.property_id AND r.starts_on<=CURRENT_DATE AND (r.ends_on IS NULL OR r.ends_on>CURRENT_DATE) AND p.status='verified' AND p.provider_account_id=NEW.provider_account_id AND v.status='verified' AND v.expires_at>CURRENT_TIMESTAMP AND NOT EXISTS(SELECT 1 FROM payout_account_verifications newer WHERE newer.payout_account_id=p.id AND newer.verified_at>v.verified_at)) THEN RAISE EXCEPTION 'Current verified payout beneficiary required' USING ERRCODE='23514';END IF;
 IF NEW.invoice_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM invoices i JOIN leases l ON l.id=i.lease_id WHERE i.id=NEW.invoice_id AND i.tenant_profile_id=NEW.tenant_profile_id AND l.property_id=NEW.property_id) THEN RAISE EXCEPTION 'Intent target tenant and property must match' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER intent_authority BEFORE INSERT ON payment_intents FOR EACH ROW EXECUTE FUNCTION rw_intent_authority_guard();
CREATE FUNCTION rw_case_grant_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE reviewer uuid; approver uuid;
BEGIN
 SELECT user_id INTO reviewer FROM platform_admins WHERE id=NEW.reviewer_admin_id;
 SELECT user_id INTO approver FROM platform_admins WHERE id=NEW.approved_by_admin_id;
 IF approver IS DISTINCT FROM NULLIF(current_setting('app.user_id',true),'')::uuid OR NOT rw_has_platform_permission(reviewer,'credit.case.read') OR NOT rw_has_platform_permission(approver,'credit.case.authorize') OR NOT EXISTS(SELECT 1 FROM credit_review_cases c WHERE c.id=NEW.credit_review_case_id AND c.credit_account_id=NEW.credit_account_id AND c.status IN ('open','under_review')) THEN RAISE EXCEPTION 'Explicit credit-review role, independent authorizer and matching open case required' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER case_grant BEFORE INSERT OR UPDATE ON credit_review_access_grants FOR EACH ROW EXECUTE FUNCTION rw_case_grant_guard();
CREATE FUNCTION rw_can_review_credit(actor uuid, subject uuid, access_grant uuid, requested_scope text) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public,pg_temp AS $$
 SELECT EXISTS(SELECT 1 FROM credit_review_access_grants g JOIN platform_admins a ON a.id=g.reviewer_admin_id JOIN credit_review_cases c ON c.id=g.credit_review_case_id
 WHERE g.id=access_grant AND a.user_id=actor AND a.status='active' AND g.credit_account_id=subject AND c.credit_account_id=subject AND c.status IN ('open','under_review') AND g.starts_at<=CURRENT_TIMESTAMP AND g.expires_at>CURRENT_TIMESTAMP AND g.revoked_at IS NULL AND requested_scope=ANY(g.allowed_scopes) AND rw_has_platform_permission(actor,'credit.case.read'));
$$;

CREATE FUNCTION rw_case_subject_guard() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF NEW.credit_dispute_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM credit_disputes d WHERE d.id=NEW.credit_dispute_id AND d.credit_account_id=NEW.credit_account_id) OR NEW.credit_risk_flag_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM credit_risk_flags f WHERE f.id=NEW.credit_risk_flag_id AND f.credit_account_id=NEW.credit_account_id) THEN RAISE EXCEPTION 'Review case must match its dispute or fraud subject' USING ERRCODE='23514';END IF;RETURN NEW;END $$;
CREATE TRIGGER review_subject BEFORE INSERT OR UPDATE ON credit_review_cases FOR EACH ROW EXECUTE FUNCTION rw_case_subject_guard();
CREATE FUNCTION rw_payout_version_guard() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF OLD.status='verified' AND (NEW.account_token_ciphertext<>OLD.account_token_ciphertext OR NEW.provider_account_id<>OLD.provider_account_id OR NEW.currency_code<>OLD.currency_code) THEN RAISE EXCEPTION 'Verified payout destination is immutable; create and verify a new account before routing funds' USING ERRCODE='23514';END IF;RETURN NEW;END $$;
CREATE TRIGGER payout_destination BEFORE UPDATE ON payout_accounts FOR EACH ROW EXECUTE FUNCTION rw_payout_version_guard();
CREATE FUNCTION rw_is_tenant(actor uuid, profile uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public,pg_temp AS $$
 SELECT EXISTS(SELECT 1 FROM tenant_profiles p JOIN tenant_identities i ON i.id=p.tenant_identity_id JOIN users u ON u.id=i.user_id WHERE p.id=profile AND i.user_id=actor AND u.status='active' AND p.identity_link_verified_at IS NOT NULL);
$$;
CREATE FUNCTION rw_is_lease_tenant(actor uuid, lease uuid) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=public,pg_temp AS $$
 SELECT EXISTS(SELECT 1 FROM lease_parties p WHERE p.lease_id=lease AND p.accepted_at IS NOT NULL AND rw_is_tenant(actor,p.tenant_profile_id));
$$;
CREATE FUNCTION rw_new_verification_guard() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 IF NEW.status<>'draft' OR NEW.current_revision_id IS NOT NULL OR NEW.applicant_user_id IS DISTINCT FROM NULLIF(current_setting('app.user_id',true),'')::uuid OR NOT EXISTS(SELECT 1 FROM organization_memberships m WHERE m.user_id=NEW.applicant_user_id AND m.organization_id=NEW.organization_id AND m.status='active') OR (NEW.kind='property_authority' AND NOT rw_can_property(NEW.applicant_user_id,NEW.organization_id,NEW.property_id,'verification.submit')) THEN RAISE EXCEPTION 'New verification starts as the authenticated authorized workspace applicant draft' USING ERRCODE='23514';END IF;RETURN NEW;END $$;
CREATE TRIGGER verification_new BEFORE INSERT ON verification_applications FOR EACH ROW EXECUTE FUNCTION rw_new_verification_guard();
CREATE FUNCTION rw_verification_created() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN
 INSERT INTO verification_application_events(organization_id,verification_application_id,to_status,actor_user_id,reason,occurred_at) VALUES(NEW.organization_id,NEW.id,'draft',NEW.applicant_user_id,'Applicant draft created',CURRENT_TIMESTAMP);RETURN NEW;END $$;
CREATE TRIGGER verification_created AFTER INSERT ON verification_applications FOR EACH ROW EXECUTE FUNCTION rw_verification_created();
CREATE FUNCTION rw_intent_target_guard() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE intent payment_intents;
BEGIN
 SELECT * INTO intent FROM payment_intents WHERE id=NEW.payment_intent_id FOR UPDATE;
 IF NOT EXISTS(SELECT 1 FROM payment_obligations o JOIN invoice_lines x ON x.id=o.invoice_line_id JOIN invoices i ON i.id=x.invoice_id JOIN leases l ON l.id=i.lease_id WHERE o.id=NEW.payment_obligation_id AND o.tenant_profile_id=intent.tenant_profile_id AND l.property_id=intent.property_id AND (intent.invoice_id IS NULL OR i.id=intent.invoice_id)) OR
 (SELECT COALESCE(SUM(t.amount_minor),0) FROM payment_intent_targets t WHERE t.payment_intent_id=intent.id)>intent.amount_minor THEN RAISE EXCEPTION 'Intent targets must match tenant, property and invoice and stay within the requested portion' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE CONSTRAINT TRIGGER intent_target AFTER INSERT ON payment_intent_targets DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_intent_target_guard();
