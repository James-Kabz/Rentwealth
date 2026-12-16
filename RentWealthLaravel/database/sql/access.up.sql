-- Generated append-only guards and workspace isolation. No application role owns tables.

CREATE FUNCTION rw_current_org() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULLIF(current_setting('app.organization_id',true),'')::uuid $$;

CREATE FUNCTION rw_current_user() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULLIF(current_setting('app.user_id',true),'')::uuid $$;

DO $$BEGIN
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_rental_app') THEN CREATE ROLE rw_rental_app NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_credit_service') THEN CREATE ROLE rw_credit_service NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_platform_service') THEN CREATE ROLE rw_platform_service NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_identity_service') THEN CREATE ROLE rw_identity_service NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
END $$;

REVOKE ALL ON TABLE countries,currencies,users,tenant_identities,documents,payment_providers,market_payment_capabilities,platform_roles,platform_admins,platform_admin_role_assignments,platform_audit_logs,support_tickets,support_messages,support_access_sessions,platform_role_permissions,organizations,organization_settings,organization_memberships,permissions,organization_roles,role_permissions,membership_roles,organization_invitations,organization_status_history,organization_deletion_requests,organization_invitation_properties,verification_applications,verification_evidence_revisions,verification_evidence_documents,verification_checks,verification_decisions,verification_application_events,plans,plan_entitlements,plan_prices,organization_subscriptions,subscription_events,subscription_usage,subscription_invoices,subscription_invoice_lines,subscription_payments,property_owners,properties,property_ownerships,property_access_grants,unit_types,units,unit_rates,property_payout_routes,property_owner_memberships,management_agreements,management_agreement_events,tenant_profiles,leases,lease_parties,lease_terms,unit_assignments,lease_invitations,installment_plans,installment_milestones,unit_transfers,transfer_quotes,transfer_quote_lines,lease_closeouts,billing_runs,invoices,invoice_lines,payment_obligations,credit_notes,obligation_adjustments,provider_accounts,payout_accounts,collection_references,payment_intents,provider_webhook_events,payments,payment_matching_events,payment_allocations,payment_reversals,receipts,settlements,settlement_items,payout_account_verifications,collection_blocks,payment_intent_targets,ledger_accounts,journal_entries,journal_postings,deposit_accounts,refunds,deposit_movements,tenant_verifications,score_policy_versions,score_rules,credit_market_rules,credit_accounts,credit_cycles,credit_cycle_inputs,credit_input_payments,credit_recalculation_runs,credit_score_events,score_snapshots,credit_disputes,credit_risk_flags,credit_cycle_exclusions,tenant_consents,credit_reports,report_share_grants,report_access_logs,document_access_grants,report_recipients,credit_review_cases,credit_review_access_grants,credit_review_access_logs,payment_disputes,verified_payment_date_corrections,maintenance_requests,maintenance_updates,notification_templates,notifications,notification_attempts,organization_audit_logs,outbox_events,idempotency_keys,referrals,referral_rewards FROM PUBLIC;

REVOKE ALL ON FUNCTION rw_reject_mutation(),rw_touch_updated_at(),rw_lock_financial_parents(),rw_validate_payment(p uuid),rw_validate_obligation(o uuid),rw_check_finance(),rw_check_billing(),rw_freeze_issued_invoice(),rw_lock_journal(),rw_freeze_journal(),rw_check_journal(),rw_check_deposit(),rw_check_transfer(),rw_check_credit_source(),rw_check_credit_payment_link(),rw_check_credit_evidence_totals(),rw_finalize_credit_cycle(),rw_freeze_policy(),rw_validate_score_event(),rw_check_score_snapshot(),rw_check_report_subject(),rw_check_consent_subject(),rw_check_report_grant(),rw_freeze_payment(),rw_check_receipt(),rw_check_shares(),rw_share_is_current(grant_id uuid, at_time timestamptz),rw_has_platform_permission(actor uuid, capability text),rw_can_property(actor uuid, org uuid, property uuid, capability text),rw_role_domain_guard(),rw_role_scope_guard(),rw_verification_revision_guard(),rw_verification_transition(),rw_property_authorized(org uuid, property uuid),rw_lease_property_guard(),rw_invitation_authority_guard(),rw_intent_authority_guard(),rw_case_grant_guard(),rw_can_review_credit(actor uuid, subject uuid, access_grant uuid, requested_scope text),rw_case_subject_guard(),rw_payout_version_guard(),rw_is_tenant(actor uuid, profile uuid),rw_is_lease_tenant(actor uuid, lease uuid),rw_new_verification_guard(),rw_verification_created(),rw_intent_target_guard(),rw_bootstrap_workspace_roles(org uuid,actor uuid),rw_current_org(),rw_current_user() FROM PUBLIC;

GRANT USAGE ON SCHEMA public TO rw_rental_app, rw_credit_service, rw_platform_service, rw_identity_service;

GRANT EXECUTE ON FUNCTION rw_current_org(),rw_current_user() TO rw_rental_app,rw_credit_service,rw_platform_service,rw_identity_service;

GRANT rw_rental_app TO rw_credit_service,rw_platform_service;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON countries FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON currencies FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON tenant_identities FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON documents FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON payment_providers FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON market_payment_capabilities FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON platform_roles FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON platform_admins FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON platform_admin_role_assignments FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON platform_audit_logs FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON support_tickets FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE support_tickets ENABLE ROW LEVEL SECURITY;

ALTER TABLE support_tickets FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON support_tickets USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON support_tickets TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON support_messages FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE support_messages ENABLE ROW LEVEL SECURITY;

ALTER TABLE support_messages FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON support_messages USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON support_messages TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON support_access_sessions FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE support_access_sessions ENABLE ROW LEVEL SECURITY;

ALTER TABLE support_access_sessions FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON support_access_sessions USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON support_access_sessions TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON platform_role_permissions FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organizations FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_settings FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_settings ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_settings FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_settings USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_settings TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_memberships FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_memberships ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_memberships FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_memberships USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_memberships TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON permissions FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_roles FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_roles ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_roles FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_roles USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_roles TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON role_permissions FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE role_permissions ENABLE ROW LEVEL SECURITY;

ALTER TABLE role_permissions FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON role_permissions USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON role_permissions TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON membership_roles FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE membership_roles ENABLE ROW LEVEL SECURITY;

ALTER TABLE membership_roles FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON membership_roles USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON membership_roles TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_invitations FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_invitations ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_invitations FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_invitations USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_invitations TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON organization_status_history FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE organization_status_history ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_status_history FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_status_history USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON organization_status_history TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_deletion_requests FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_deletion_requests ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_deletion_requests FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_deletion_requests USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_deletion_requests TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_invitation_properties FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_invitation_properties ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_invitation_properties FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_invitation_properties USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_invitation_properties TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON verification_applications FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE verification_applications ENABLE ROW LEVEL SECURITY;

ALTER TABLE verification_applications FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verification_applications USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON verification_applications TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON verification_evidence_revisions FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE verification_evidence_revisions ENABLE ROW LEVEL SECURITY;

ALTER TABLE verification_evidence_revisions FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verification_evidence_revisions USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON verification_evidence_revisions TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON verification_evidence_documents FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE verification_evidence_documents ENABLE ROW LEVEL SECURITY;

ALTER TABLE verification_evidence_documents FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verification_evidence_documents USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON verification_evidence_documents TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON verification_checks FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE verification_checks ENABLE ROW LEVEL SECURITY;

ALTER TABLE verification_checks FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verification_checks USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON verification_checks TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON verification_decisions FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE verification_decisions ENABLE ROW LEVEL SECURITY;

ALTER TABLE verification_decisions FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verification_decisions USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON verification_decisions TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON verification_application_events FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE verification_application_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE verification_application_events FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verification_application_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON verification_application_events TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON plans FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON plan_entitlements FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON plan_prices FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON organization_subscriptions FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organization_subscriptions ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_subscriptions FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_subscriptions USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON organization_subscriptions TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON subscription_events FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE subscription_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE subscription_events FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON subscription_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON subscription_events TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON subscription_usage FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE subscription_usage ENABLE ROW LEVEL SECURITY;

ALTER TABLE subscription_usage FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON subscription_usage USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON subscription_usage TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON subscription_invoices FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE subscription_invoices ENABLE ROW LEVEL SECURITY;

ALTER TABLE subscription_invoices FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON subscription_invoices USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON subscription_invoices TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON subscription_invoice_lines FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE subscription_invoice_lines ENABLE ROW LEVEL SECURITY;

ALTER TABLE subscription_invoice_lines FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON subscription_invoice_lines USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON subscription_invoice_lines TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON subscription_payments FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE subscription_payments ENABLE ROW LEVEL SECURITY;

ALTER TABLE subscription_payments FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON subscription_payments USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON subscription_payments TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON property_owners FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE property_owners ENABLE ROW LEVEL SECURITY;

ALTER TABLE property_owners FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON property_owners USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON property_owners TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON properties FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE properties ENABLE ROW LEVEL SECURITY;

ALTER TABLE properties FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON properties USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON properties TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON property_ownerships FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE property_ownerships ENABLE ROW LEVEL SECURITY;

ALTER TABLE property_ownerships FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON property_ownerships USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON property_ownerships TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON property_access_grants FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE property_access_grants ENABLE ROW LEVEL SECURITY;

ALTER TABLE property_access_grants FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON property_access_grants USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON property_access_grants TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON unit_types FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE unit_types ENABLE ROW LEVEL SECURITY;

ALTER TABLE unit_types FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON unit_types USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON unit_types TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON units FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE units ENABLE ROW LEVEL SECURITY;

ALTER TABLE units FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON units USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON units TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON unit_rates FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE unit_rates ENABLE ROW LEVEL SECURITY;

ALTER TABLE unit_rates FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON unit_rates USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON unit_rates TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON property_payout_routes FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE property_payout_routes ENABLE ROW LEVEL SECURITY;

ALTER TABLE property_payout_routes FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON property_payout_routes USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON property_payout_routes TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON property_owner_memberships FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE property_owner_memberships ENABLE ROW LEVEL SECURITY;

ALTER TABLE property_owner_memberships FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON property_owner_memberships USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON property_owner_memberships TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON management_agreements FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE management_agreements ENABLE ROW LEVEL SECURITY;

ALTER TABLE management_agreements FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON management_agreements USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON management_agreements TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON management_agreement_events FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE management_agreement_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE management_agreement_events FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON management_agreement_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON management_agreement_events TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON tenant_profiles FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE tenant_profiles ENABLE ROW LEVEL SECURITY;

ALTER TABLE tenant_profiles FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON tenant_profiles USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON tenant_profiles TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON leases FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE leases ENABLE ROW LEVEL SECURITY;

ALTER TABLE leases FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON leases USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON leases TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON lease_parties FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE lease_parties ENABLE ROW LEVEL SECURITY;

ALTER TABLE lease_parties FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON lease_parties USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON lease_parties TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON lease_terms FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE lease_terms ENABLE ROW LEVEL SECURITY;

ALTER TABLE lease_terms FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON lease_terms USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON lease_terms TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON unit_assignments FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE unit_assignments ENABLE ROW LEVEL SECURITY;

ALTER TABLE unit_assignments FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON unit_assignments USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON unit_assignments TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON lease_invitations FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE lease_invitations ENABLE ROW LEVEL SECURITY;

ALTER TABLE lease_invitations FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON lease_invitations USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON lease_invitations TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON installment_plans FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE installment_plans ENABLE ROW LEVEL SECURITY;

ALTER TABLE installment_plans FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON installment_plans USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON installment_plans TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON installment_milestones FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE installment_milestones ENABLE ROW LEVEL SECURITY;

ALTER TABLE installment_milestones FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON installment_milestones USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON installment_milestones TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON unit_transfers FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE unit_transfers ENABLE ROW LEVEL SECURITY;

ALTER TABLE unit_transfers FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON unit_transfers USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON unit_transfers TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON transfer_quotes FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE transfer_quotes ENABLE ROW LEVEL SECURITY;

ALTER TABLE transfer_quotes FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON transfer_quotes USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON transfer_quotes TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON transfer_quote_lines FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE transfer_quote_lines ENABLE ROW LEVEL SECURITY;

ALTER TABLE transfer_quote_lines FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON transfer_quote_lines USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON transfer_quote_lines TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON lease_closeouts FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE lease_closeouts ENABLE ROW LEVEL SECURITY;

ALTER TABLE lease_closeouts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON lease_closeouts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON lease_closeouts TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON billing_runs FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE billing_runs ENABLE ROW LEVEL SECURITY;

ALTER TABLE billing_runs FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON billing_runs USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON billing_runs TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON invoices FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;

ALTER TABLE invoices FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON invoices USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON invoices TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON invoice_lines FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE invoice_lines ENABLE ROW LEVEL SECURITY;

ALTER TABLE invoice_lines FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON invoice_lines USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON invoice_lines TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON payment_obligations FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE payment_obligations ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_obligations FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_obligations USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON payment_obligations TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_notes FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE credit_notes ENABLE ROW LEVEL SECURITY;

ALTER TABLE credit_notes FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON credit_notes USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON credit_notes TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON obligation_adjustments FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE obligation_adjustments ENABLE ROW LEVEL SECURITY;

ALTER TABLE obligation_adjustments FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON obligation_adjustments USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON obligation_adjustments TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON provider_accounts FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE provider_accounts ENABLE ROW LEVEL SECURITY;

ALTER TABLE provider_accounts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON provider_accounts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON provider_accounts TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON payout_accounts FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE payout_accounts ENABLE ROW LEVEL SECURITY;

ALTER TABLE payout_accounts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payout_accounts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON payout_accounts TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON collection_references FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE collection_references ENABLE ROW LEVEL SECURITY;

ALTER TABLE collection_references FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON collection_references USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON collection_references TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON payment_intents FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE payment_intents ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_intents FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_intents USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON payment_intents TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON provider_webhook_events FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE provider_webhook_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE provider_webhook_events FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON provider_webhook_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON provider_webhook_events TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON payments FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

ALTER TABLE payments FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payments USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON payments TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON payment_matching_events FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE payment_matching_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_matching_events FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_matching_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON payment_matching_events TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON payment_allocations FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE payment_allocations ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_allocations FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_allocations USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON payment_allocations TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON payment_reversals FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE payment_reversals ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_reversals FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_reversals USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON payment_reversals TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON receipts FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE receipts ENABLE ROW LEVEL SECURITY;

ALTER TABLE receipts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON receipts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON receipts TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON settlements FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE settlements ENABLE ROW LEVEL SECURITY;

ALTER TABLE settlements FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON settlements USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON settlements TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON settlement_items FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE settlement_items ENABLE ROW LEVEL SECURITY;

ALTER TABLE settlement_items FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON settlement_items USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON settlement_items TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON payout_account_verifications FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE payout_account_verifications ENABLE ROW LEVEL SECURITY;

ALTER TABLE payout_account_verifications FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payout_account_verifications USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON payout_account_verifications TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON collection_blocks FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE collection_blocks ENABLE ROW LEVEL SECURITY;

ALTER TABLE collection_blocks FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON collection_blocks USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON collection_blocks TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON payment_intent_targets FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE payment_intent_targets ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_intent_targets FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_intent_targets USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON payment_intent_targets TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON ledger_accounts FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE ledger_accounts ENABLE ROW LEVEL SECURITY;

ALTER TABLE ledger_accounts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON ledger_accounts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON ledger_accounts TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON journal_entries FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE journal_entries ENABLE ROW LEVEL SECURITY;

ALTER TABLE journal_entries FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON journal_entries USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON journal_entries TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON journal_postings FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE journal_postings ENABLE ROW LEVEL SECURITY;

ALTER TABLE journal_postings FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON journal_postings USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON journal_postings TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON deposit_accounts FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE deposit_accounts ENABLE ROW LEVEL SECURITY;

ALTER TABLE deposit_accounts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON deposit_accounts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON deposit_accounts TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON refunds FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE refunds ENABLE ROW LEVEL SECURITY;

ALTER TABLE refunds FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON refunds USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON refunds TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON deposit_movements FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE deposit_movements ENABLE ROW LEVEL SECURITY;

ALTER TABLE deposit_movements FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON deposit_movements USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON deposit_movements TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON tenant_verifications FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON score_policy_versions FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON score_rules FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_market_rules FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_accounts FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_cycles FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_cycle_inputs FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE credit_cycle_inputs ENABLE ROW LEVEL SECURITY;

ALTER TABLE credit_cycle_inputs FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON credit_cycle_inputs USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON credit_cycle_inputs TO rw_credit_service;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_input_payments FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE credit_input_payments ENABLE ROW LEVEL SECURITY;

ALTER TABLE credit_input_payments FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON credit_input_payments USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON credit_input_payments TO rw_credit_service;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_recalculation_runs FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_score_events FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON score_snapshots FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_disputes FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_risk_flags FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_cycle_exclusions FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE credit_cycle_exclusions ENABLE ROW LEVEL SECURITY;

ALTER TABLE credit_cycle_exclusions FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON credit_cycle_exclusions USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON credit_cycle_exclusions TO rw_credit_service;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON tenant_consents FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_reports FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON report_share_grants FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON report_access_logs FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON document_access_grants FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON report_recipients FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_review_cases FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON credit_review_access_grants FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON credit_review_access_logs FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON payment_disputes FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE payment_disputes ENABLE ROW LEVEL SECURITY;

ALTER TABLE payment_disputes FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON payment_disputes USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON payment_disputes TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON verified_payment_date_corrections FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE verified_payment_date_corrections ENABLE ROW LEVEL SECURITY;

ALTER TABLE verified_payment_date_corrections FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON verified_payment_date_corrections USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON verified_payment_date_corrections TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON maintenance_requests FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE maintenance_requests ENABLE ROW LEVEL SECURITY;

ALTER TABLE maintenance_requests FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON maintenance_requests USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON maintenance_requests TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON maintenance_updates FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE maintenance_updates ENABLE ROW LEVEL SECURITY;

ALTER TABLE maintenance_updates FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON maintenance_updates USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON maintenance_updates TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON notification_templates FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON notifications FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

ALTER TABLE notifications FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON notifications USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON notifications TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON notification_attempts FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE notification_attempts ENABLE ROW LEVEL SECURITY;

ALTER TABLE notification_attempts FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON notification_attempts USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON notification_attempts TO rw_rental_app;

CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON organization_audit_logs FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();

ALTER TABLE organization_audit_logs ENABLE ROW LEVEL SECURITY;

ALTER TABLE organization_audit_logs FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON organization_audit_logs USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT ON organization_audit_logs TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON outbox_events FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON idempotency_keys FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE idempotency_keys ENABLE ROW LEVEL SECURITY;

ALTER TABLE idempotency_keys FORCE ROW LEVEL SECURITY;

CREATE POLICY workspace_isolation ON idempotency_keys USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());

GRANT SELECT,INSERT,UPDATE ON idempotency_keys TO rw_rental_app;

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON referrals FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

CREATE TRIGGER touch_updated_at BEFORE UPDATE ON referral_rewards FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();

ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE organizations FORCE ROW LEVEL SECURITY;
CREATE POLICY organization_context ON organizations USING (id=rw_current_org())
 WITH CHECK (id=rw_current_org() AND rw_current_user() IS NOT NULL);
GRANT SELECT,INSERT,UPDATE ON organizations TO rw_rental_app;

GRANT SELECT ON countries,currencies,payment_providers,market_payment_capabilities,permissions,plans,plan_prices,plan_entitlements,notification_templates TO rw_rental_app;

GRANT SELECT,INSERT,UPDATE ON users,tenant_identities,documents,tenant_verifications,tenant_consents,document_access_grants TO rw_identity_service;

GRANT SELECT ON tenant_identities,tenant_verifications,tenant_consents,documents TO rw_credit_service;

GRANT SELECT,INSERT,UPDATE ON credit_accounts,credit_cycles,credit_recalculation_runs,credit_disputes,credit_risk_flags,tenant_consents,report_share_grants TO rw_credit_service;

GRANT SELECT,INSERT ON credit_score_events,score_snapshots,credit_reports,report_access_logs TO rw_credit_service;

GRANT SELECT ON score_policy_versions,score_rules,credit_market_rules TO rw_credit_service;

GRANT SELECT,INSERT,UPDATE ON platform_admins,platform_roles,platform_admin_role_assignments,plans,plan_prices,plan_entitlements,score_policy_versions,score_rules,credit_market_rules,payment_providers,market_payment_capabilities,notification_templates,referrals,referral_rewards TO rw_platform_service;

GRANT SELECT,INSERT ON platform_audit_logs TO rw_platform_service;

ALTER TABLE outbox_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE outbox_events FORCE ROW LEVEL SECURITY;
CREATE POLICY workspace_outbox ON outbox_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());
CREATE POLICY private_service_outbox ON outbox_events TO rw_credit_service,rw_platform_service USING (organization_id IS NULL) WITH CHECK (organization_id IS NULL);
GRANT SELECT,INSERT,UPDATE ON outbox_events TO rw_rental_app;

GRANT EXECUTE ON FUNCTION rw_validate_payment(uuid),rw_validate_obligation(uuid) TO rw_rental_app;

-- Trigger functions execute on writes; direct mutation helper functions are not public APIs.
GRANT EXECUTE ON FUNCTION rw_share_is_current(uuid,timestamptz) TO rw_credit_service;

CREATE VIEW v_obligation_balances WITH (security_invoker=true) AS
SELECT o.organization_id,o.id AS obligation_id,o.currency_code,o.tenant_profile_id,l.invoice_id,o.due_at,o.grace_ends_at,l.charge_kind,
 o.amount_minor+COALESCE(adj.total,0) AS adjusted_due_minor,COALESCE(a.total,0) AS paid_minor,
 o.amount_minor+COALESCE(adj.total,0)-COALESCE(a.total,0) AS balance_minor,
 CASE WHEN CURRENT_TIMESTAMP>o.grace_ends_at THEN o.amount_minor+COALESCE(adj.total,0)-COALESCE(a.total,0) ELSE 0 END AS overdue_minor
FROM payment_obligations o JOIN invoice_lines l ON l.id=o.invoice_line_id JOIN invoices i ON i.id=l.invoice_id
LEFT JOIN LATERAL(SELECT SUM(signed_amount_minor) AS total FROM obligation_adjustments WHERE payment_obligation_id=o.id)adj ON true
LEFT JOIN LATERAL(SELECT SUM(CASE WHEN entry_type='apply' THEN amount_minor ELSE -amount_minor END) AS total FROM payment_allocations WHERE payment_obligation_id=o.id)a ON true
WHERE o.status='active' AND i.status='issued';

CREATE VIEW v_invoice_balances WITH (security_invoker=true) AS
SELECT i.organization_id,i.id AS invoice_id,i.invoice_number,i.currency_code,i.tenant_profile_id,i.lease_id,
 COALESCE(SUM(b.adjusted_due_minor),0) AS amount_due_minor,COALESCE(SUM(b.paid_minor),0) AS paid_minor,
 COALESCE(SUM(b.balance_minor),0) AS balance_minor,COALESCE(SUM(b.overdue_minor),0) AS overdue_minor
FROM invoices i LEFT JOIN v_obligation_balances b ON b.invoice_id=i.id WHERE i.status='issued'
GROUP BY i.organization_id,i.id,i.invoice_number,i.currency_code,i.tenant_profile_id,i.lease_id;

CREATE VIEW v_unallocated_cash WITH (security_invoker=true) AS
SELECT p.organization_id,p.id AS payment_id,p.tenant_profile_id,p.currency_code,
 p.amount_minor-COALESCE(a.total,0)-COALESCE(r.total,0)-COALESCE(f.total,0) AS unallocated_minor
FROM payments p
LEFT JOIN LATERAL(SELECT SUM(CASE WHEN entry_type='apply' THEN amount_minor ELSE -amount_minor END) AS total FROM payment_allocations WHERE payment_id=p.id)a ON true
LEFT JOIN LATERAL(SELECT SUM(amount_minor) AS total FROM payment_reversals WHERE payment_id=p.id)r ON true
LEFT JOIN LATERAL(SELECT SUM(amount_minor) AS total FROM refunds WHERE payment_id=p.id AND status NOT IN ('failed','cancelled'))f ON true
WHERE p.status='confirmed';

CREATE VIEW v_deposit_balances WITH (security_invoker=true) AS
SELECT d.organization_id,d.id AS deposit_account_id,d.currency_code,d.tenant_profile_id,d.lease_id,
 COALESCE(m.total,0) AS liability_minor,COALESCE(r.total,0) AS reserved_refund_minor,
 COALESCE(m.total,0)-COALESCE(r.total,0) AS available_minor
FROM deposit_accounts d
LEFT JOIN LATERAL(SELECT SUM(signed_amount_minor) AS total FROM deposit_movements WHERE deposit_account_id=d.id)m ON true
LEFT JOIN LATERAL(SELECT SUM(amount_minor) AS total FROM refunds WHERE deposit_account_id=d.id AND status IN ('requested','approved','processing'))r ON true;

CREATE VIEW v_unit_availability WITH (security_invoker=true) AS
SELECT u.organization_id,u.id AS unit_id,u.property_id,u.unit_number,u.currency_code,
 CASE WHEN u.physical_status<>'ready' THEN u.physical_status
 WHEN EXISTS(SELECT 1 FROM unit_assignments a WHERE a.unit_id=u.id AND a.status IN ('active','ended')
 AND a.starts_on<=(CURRENT_TIMESTAMP AT TIME ZONE p.timezone)::date AND (a.ends_on IS NULL OR a.ends_on>(CURRENT_TIMESTAMP AT TIME ZONE p.timezone)::date)) THEN 'occupied'
 WHEN EXISTS(SELECT 1 FROM unit_assignments a WHERE a.unit_id=u.id AND a.status='reserved') THEN 'reserved'
 ELSE 'vacant' END AS availability
FROM units u JOIN properties p ON p.id=u.property_id;

GRANT SELECT ON v_obligation_balances,v_invoice_balances,v_unallocated_cash,v_deposit_balances,v_unit_availability TO rw_rental_app;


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
