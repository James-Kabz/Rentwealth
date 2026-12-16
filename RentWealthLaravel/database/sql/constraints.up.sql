ALTER TABLE tenant_identities ADD CONSTRAINT fk_tenant_identities_user_id FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_identities ADD CONSTRAINT fk_tenant_identities_residency_country_code FOREIGN KEY (residency_country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_identities ADD CONSTRAINT fk_tenant_identities_merged_into_identity_id FOREIGN KEY (merged_into_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE documents ADD CONSTRAINT fk_documents_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE documents ADD CONSTRAINT fk_documents_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE documents ADD CONSTRAINT fk_documents_uploaded_by_user_id FOREIGN KEY (uploaded_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE market_payment_capabilities ADD CONSTRAINT fk_market_payment_capabilities_provider_id FOREIGN KEY (provider_id) REFERENCES payment_providers (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE market_payment_capabilities ADD CONSTRAINT fk_market_payment_capabilities_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE market_payment_capabilities ADD CONSTRAINT fk_market_payment_capabilities_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_admins ADD CONSTRAINT fk_platform_admins_user_id FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_admins ADD CONSTRAINT fk_platform_admins_approved_by_admin_id FOREIGN KEY (approved_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_admin_role_assignments ADD CONSTRAINT fk_platform_admin_role_assignments_platform_admin_id FOREIGN KEY (platform_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_admin_role_assignments ADD CONSTRAINT fk_platform_admin_role_assignments_platform_role_id FOREIGN KEY (platform_role_id) REFERENCES platform_roles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_audit_logs ADD CONSTRAINT fk_platform_audit_logs_platform_admin_id FOREIGN KEY (platform_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_audit_logs ADD CONSTRAINT fk_platform_audit_logs_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_audit_logs ADD CONSTRAINT fk_platform_audit_logs_support_access_session_id FOREIGN KEY (organization_id, support_access_session_id) REFERENCES support_access_sessions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_tickets ADD CONSTRAINT fk_support_tickets_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_tickets ADD CONSTRAINT fk_support_tickets_opened_by_membership_id FOREIGN KEY (organization_id, opened_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_tickets ADD CONSTRAINT fk_support_tickets_assigned_admin_id FOREIGN KEY (assigned_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_messages ADD CONSTRAINT fk_support_messages_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_messages ADD CONSTRAINT fk_support_messages_support_ticket_id FOREIGN KEY (organization_id, support_ticket_id) REFERENCES support_tickets (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_messages ADD CONSTRAINT fk_support_messages_author_user_id FOREIGN KEY (author_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_messages ADD CONSTRAINT fk_support_messages_attachment_document_id FOREIGN KEY (attachment_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_access_sessions ADD CONSTRAINT fk_support_access_sessions_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_access_sessions ADD CONSTRAINT fk_support_access_sessions_support_ticket_id FOREIGN KEY (organization_id, support_ticket_id) REFERENCES support_tickets (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_access_sessions ADD CONSTRAINT fk_support_access_sessions_platform_admin_id FOREIGN KEY (platform_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE support_access_sessions ADD CONSTRAINT fk_support_access_sessions_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_role_permissions ADD CONSTRAINT fk_platform_role_permissions_platform_role_id FOREIGN KEY (platform_role_id) REFERENCES platform_roles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE platform_role_permissions ADD CONSTRAINT fk_platform_role_permissions_permission_id FOREIGN KEY (permission_id) REFERENCES permissions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organizations ADD CONSTRAINT fk_organizations_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organizations ADD CONSTRAINT fk_organizations_default_currency_code FOREIGN KEY (default_currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organizations ADD CONSTRAINT fk_organizations_owner_user_id FOREIGN KEY (owner_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_settings ADD CONSTRAINT fk_organization_settings_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_memberships ADD CONSTRAINT fk_organization_memberships_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_memberships ADD CONSTRAINT fk_organization_memberships_user_id FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_roles ADD CONSTRAINT fk_organization_roles_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE role_permissions ADD CONSTRAINT fk_role_permissions_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE role_permissions ADD CONSTRAINT fk_role_permissions_organization_role_id FOREIGN KEY (organization_id, organization_role_id) REFERENCES organization_roles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE role_permissions ADD CONSTRAINT fk_role_permissions_permission_id FOREIGN KEY (permission_id) REFERENCES permissions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE membership_roles ADD CONSTRAINT fk_membership_roles_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE membership_roles ADD CONSTRAINT fk_membership_roles_membership_id FOREIGN KEY (organization_id, membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE membership_roles ADD CONSTRAINT fk_membership_roles_organization_role_id FOREIGN KEY (organization_id, organization_role_id) REFERENCES organization_roles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE membership_roles ADD CONSTRAINT fk_membership_roles_property_owner_id FOREIGN KEY (organization_id, property_owner_id) REFERENCES property_owners (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE membership_roles ADD CONSTRAINT fk_membership_roles_granted_by_membership_id FOREIGN KEY (organization_id, granted_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitations ADD CONSTRAINT fk_organization_invitations_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitations ADD CONSTRAINT fk_organization_invitations_organization_role_id FOREIGN KEY (organization_id, organization_role_id) REFERENCES organization_roles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitations ADD CONSTRAINT fk_organization_invitations_invited_by_membership_id FOREIGN KEY (organization_id, invited_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitations ADD CONSTRAINT fk_organization_invitations_accepted_by_user_id FOREIGN KEY (accepted_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitations ADD CONSTRAINT fk_organization_invitations_property_owner_id FOREIGN KEY (organization_id, property_owner_id) REFERENCES property_owners (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_status_history ADD CONSTRAINT fk_organization_status_history_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_status_history ADD CONSTRAINT fk_organization_status_history_changed_by_user_id FOREIGN KEY (changed_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_deletion_requests ADD CONSTRAINT fk_organization_deletion_requests_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_deletion_requests ADD CONSTRAINT fk_organization_deletion_requests_requested_by_membership_id FOREIGN KEY (organization_id, requested_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_deletion_requests ADD CONSTRAINT fk_organization_deletion_requests_reviewed_by_admin_id FOREIGN KEY (reviewed_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitation_properties ADD CONSTRAINT fk_organization_invitation_properties_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitation_properties ADD CONSTRAINT fk_organization_invitation_properties_organizati_7478e452bf FOREIGN KEY (organization_id, organization_invitation_id) REFERENCES organization_invitations (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_invitation_properties ADD CONSTRAINT fk_organization_invitation_properties_property_id FOREIGN KEY (organization_id, property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_applicant_user_id FOREIGN KEY (applicant_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_property_id FOREIGN KEY (organization_id, property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_management_agreement_id FOREIGN KEY (organization_id, management_agreement_id) REFERENCES management_agreements (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_current_revision_id FOREIGN KEY (organization_id, current_revision_id) REFERENCES verification_evidence_revisions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_verification_applications_assigned_reviewer_admin_id FOREIGN KEY (assigned_reviewer_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_revisions ADD CONSTRAINT fk_verification_evidence_revisions_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_revisions ADD CONSTRAINT fk_verification_evidence_revisions_verification__b72ff1b239 FOREIGN KEY (organization_id, verification_application_id) REFERENCES verification_applications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_revisions ADD CONSTRAINT fk_verification_evidence_revisions_submitted_by_user_id FOREIGN KEY (submitted_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_documents ADD CONSTRAINT fk_verification_evidence_documents_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_documents ADD CONSTRAINT fk_verification_evidence_documents_verification__c11a4a88ac FOREIGN KEY (organization_id, verification_application_id) REFERENCES verification_applications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_documents ADD CONSTRAINT fk_verification_evidence_documents_revision_id FOREIGN KEY (organization_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_documents ADD CONSTRAINT fk_verification_evidence_documents_document_id FOREIGN KEY (document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_checks ADD CONSTRAINT fk_verification_checks_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_checks ADD CONSTRAINT fk_verification_checks_verification_application_id FOREIGN KEY (organization_id, verification_application_id) REFERENCES verification_applications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_checks ADD CONSTRAINT fk_verification_checks_revision_id FOREIGN KEY (organization_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_checks ADD CONSTRAINT fk_verification_checks_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_checks ADD CONSTRAINT fk_verification_checks_performed_by_admin_id FOREIGN KEY (performed_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_decisions ADD CONSTRAINT fk_verification_decisions_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_decisions ADD CONSTRAINT fk_verification_decisions_verification_application_id FOREIGN KEY (organization_id, verification_application_id) REFERENCES verification_applications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_decisions ADD CONSTRAINT fk_verification_decisions_revision_id FOREIGN KEY (organization_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_decisions ADD CONSTRAINT fk_verification_decisions_reviewer_admin_id FOREIGN KEY (reviewer_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_application_events ADD CONSTRAINT fk_verification_application_events_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_application_events ADD CONSTRAINT fk_verification_application_events_verification__c5d02afb69 FOREIGN KEY (organization_id, verification_application_id) REFERENCES verification_applications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_application_events ADD CONSTRAINT fk_verification_application_events_revision_id FOREIGN KEY (organization_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_application_events ADD CONSTRAINT fk_verification_application_events_actor_user_id FOREIGN KEY (actor_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE plan_entitlements ADD CONSTRAINT fk_plan_entitlements_plan_id FOREIGN KEY (plan_id) REFERENCES plans (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE plan_prices ADD CONSTRAINT fk_plan_prices_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE plan_prices ADD CONSTRAINT fk_plan_prices_plan_id FOREIGN KEY (plan_id) REFERENCES plans (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE plan_prices ADD CONSTRAINT fk_plan_prices_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_subscriptions ADD CONSTRAINT fk_organization_subscriptions_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_subscriptions ADD CONSTRAINT fk_organization_subscriptions_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_subscriptions ADD CONSTRAINT fk_organization_subscriptions_plan_price_id FOREIGN KEY (plan_price_id, currency_code) REFERENCES plan_prices (id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_events ADD CONSTRAINT fk_subscription_events_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_events ADD CONSTRAINT fk_subscription_events_subscription_id FOREIGN KEY (organization_id, subscription_id) REFERENCES organization_subscriptions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_events ADD CONSTRAINT fk_subscription_events_previous_plan_price_id FOREIGN KEY (previous_plan_price_id) REFERENCES plan_prices (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_events ADD CONSTRAINT fk_subscription_events_new_plan_price_id FOREIGN KEY (new_plan_price_id) REFERENCES plan_prices (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_usage ADD CONSTRAINT fk_subscription_usage_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_usage ADD CONSTRAINT fk_subscription_usage_subscription_id FOREIGN KEY (organization_id, subscription_id) REFERENCES organization_subscriptions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_invoices ADD CONSTRAINT fk_subscription_invoices_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_invoices ADD CONSTRAINT fk_subscription_invoices_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_invoices ADD CONSTRAINT fk_subscription_invoices_subscription_id FOREIGN KEY (organization_id, subscription_id, currency_code) REFERENCES organization_subscriptions (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_invoice_lines ADD CONSTRAINT fk_subscription_invoice_lines_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_invoice_lines ADD CONSTRAINT fk_subscription_invoice_lines_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_invoice_lines ADD CONSTRAINT fk_subscription_invoice_lines_subscription_invoice_id FOREIGN KEY (organization_id, subscription_invoice_id, currency_code) REFERENCES subscription_invoices (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_payments ADD CONSTRAINT fk_subscription_payments_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_payments ADD CONSTRAINT fk_subscription_payments_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_payments ADD CONSTRAINT fk_subscription_payments_subscription_invoice_id FOREIGN KEY (organization_id, subscription_invoice_id, currency_code) REFERENCES subscription_invoices (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE subscription_payments ADD CONSTRAINT fk_subscription_payments_provider_id FOREIGN KEY (provider_id) REFERENCES payment_providers (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_owners ADD CONSTRAINT fk_property_owners_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_owners ADD CONSTRAINT fk_property_owners_contact_document_id FOREIGN KEY (contact_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE properties ADD CONSTRAINT fk_properties_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE properties ADD CONSTRAINT fk_properties_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE properties ADD CONSTRAINT fk_properties_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_ownerships ADD CONSTRAINT fk_property_ownerships_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_ownerships ADD CONSTRAINT fk_property_ownerships_property_id FOREIGN KEY (organization_id, property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_ownerships ADD CONSTRAINT fk_property_ownerships_property_owner_id FOREIGN KEY (organization_id, property_owner_id) REFERENCES property_owners (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_access_grants ADD CONSTRAINT fk_property_access_grants_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_access_grants ADD CONSTRAINT fk_property_access_grants_property_id FOREIGN KEY (organization_id, property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_access_grants ADD CONSTRAINT fk_property_access_grants_granted_by_membership_id FOREIGN KEY (organization_id, granted_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_access_grants ADD CONSTRAINT fk_property_access_grants_membership_role_id FOREIGN KEY (organization_id, membership_role_id) REFERENCES membership_roles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_types ADD CONSTRAINT fk_unit_types_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE units ADD CONSTRAINT fk_units_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE units ADD CONSTRAINT fk_units_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE units ADD CONSTRAINT fk_units_property_id FOREIGN KEY (organization_id, property_id, currency_code) REFERENCES properties (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE units ADD CONSTRAINT fk_units_unit_type_id FOREIGN KEY (organization_id, unit_type_id) REFERENCES unit_types (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_rates ADD CONSTRAINT fk_unit_rates_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_rates ADD CONSTRAINT fk_unit_rates_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_rates ADD CONSTRAINT fk_unit_rates_unit_id FOREIGN KEY (organization_id, unit_id, currency_code) REFERENCES units (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_payout_routes ADD CONSTRAINT fk_property_payout_routes_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_payout_routes ADD CONSTRAINT fk_property_payout_routes_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_payout_routes ADD CONSTRAINT fk_property_payout_routes_property_id FOREIGN KEY (organization_id, property_id, currency_code) REFERENCES properties (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_payout_routes ADD CONSTRAINT fk_property_payout_routes_property_owner_id FOREIGN KEY (organization_id, property_owner_id) REFERENCES property_owners (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_payout_routes ADD CONSTRAINT fk_property_payout_routes_payout_account_id FOREIGN KEY (organization_id, payout_account_id, currency_code) REFERENCES payout_accounts (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_payout_routes ADD CONSTRAINT fk_property_payout_routes_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_owner_memberships ADD CONSTRAINT fk_property_owner_memberships_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_owner_memberships ADD CONSTRAINT fk_property_owner_memberships_property_owner_id FOREIGN KEY (organization_id, property_owner_id) REFERENCES property_owners (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_owner_memberships ADD CONSTRAINT fk_property_owner_memberships_membership_id FOREIGN KEY (organization_id, membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_owner_memberships ADD CONSTRAINT fk_property_owner_memberships_verified_by_membership_id FOREIGN KEY (organization_id, verified_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreements ADD CONSTRAINT fk_management_agreements_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreements ADD CONSTRAINT fk_management_agreements_property_id FOREIGN KEY (organization_id, property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreements ADD CONSTRAINT fk_management_agreements_property_owner_id FOREIGN KEY (organization_id, property_owner_id) REFERENCES property_owners (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreements ADD CONSTRAINT fk_management_agreements_mandate_document_id FOREIGN KEY (mandate_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreements ADD CONSTRAINT fk_management_agreements_verified_by_admin_id FOREIGN KEY (verified_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreement_events ADD CONSTRAINT fk_management_agreement_events_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreement_events ADD CONSTRAINT fk_management_agreement_events_management_agreement_id FOREIGN KEY (organization_id, management_agreement_id) REFERENCES management_agreements (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE management_agreement_events ADD CONSTRAINT fk_management_agreement_events_actor_user_id FOREIGN KEY (actor_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_profiles ADD CONSTRAINT fk_tenant_profiles_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_profiles ADD CONSTRAINT fk_tenant_profiles_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE leases ADD CONSTRAINT fk_leases_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE leases ADD CONSTRAINT fk_leases_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE leases ADD CONSTRAINT fk_leases_previous_lease_id FOREIGN KEY (organization_id, previous_lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE leases ADD CONSTRAINT fk_leases_accepted_document_id FOREIGN KEY (accepted_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE leases ADD CONSTRAINT fk_leases_property_id FOREIGN KEY (organization_id, property_id, currency_code) REFERENCES properties (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_parties ADD CONSTRAINT fk_lease_parties_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_parties ADD CONSTRAINT fk_lease_parties_lease_id FOREIGN KEY (organization_id, lease_id) REFERENCES leases (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_parties ADD CONSTRAINT fk_lease_parties_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_terms ADD CONSTRAINT fk_lease_terms_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_terms ADD CONSTRAINT fk_lease_terms_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_terms ADD CONSTRAINT fk_lease_terms_lease_id FOREIGN KEY (organization_id, lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_terms ADD CONSTRAINT fk_lease_terms_accepted_by_user_id FOREIGN KEY (accepted_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_assignments ADD CONSTRAINT fk_unit_assignments_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_assignments ADD CONSTRAINT fk_unit_assignments_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_assignments ADD CONSTRAINT fk_unit_assignments_lease_id FOREIGN KEY (organization_id, lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_assignments ADD CONSTRAINT fk_unit_assignments_unit_id FOREIGN KEY (organization_id, unit_id, currency_code) REFERENCES units (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_invitations ADD CONSTRAINT fk_lease_invitations_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_invitations ADD CONSTRAINT fk_lease_invitations_lease_id FOREIGN KEY (organization_id, lease_id) REFERENCES leases (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_invitations ADD CONSTRAINT fk_lease_invitations_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_plans ADD CONSTRAINT fk_installment_plans_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_plans ADD CONSTRAINT fk_installment_plans_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_plans ADD CONSTRAINT fk_installment_plans_lease_term_id FOREIGN KEY (organization_id, lease_term_id, currency_code) REFERENCES lease_terms (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_plans ADD CONSTRAINT fk_installment_plans_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_plans ADD CONSTRAINT fk_installment_plans_accepted_by_user_id FOREIGN KEY (accepted_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_plans ADD CONSTRAINT fk_installment_plans_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_milestones ADD CONSTRAINT fk_installment_milestones_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_milestones ADD CONSTRAINT fk_installment_milestones_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE installment_milestones ADD CONSTRAINT fk_installment_milestones_installment_plan_id FOREIGN KEY (organization_id, installment_plan_id, currency_code) REFERENCES installment_plans (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_old_assignment_id FOREIGN KEY (organization_id, old_assignment_id, currency_code) REFERENCES unit_assignments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_new_assignment_id FOREIGN KEY (organization_id, new_assignment_id, currency_code) REFERENCES unit_assignments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_target_unit_id FOREIGN KEY (organization_id, target_unit_id, currency_code) REFERENCES units (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_accepted_by_user_id FOREIGN KEY (accepted_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_transfers ADD CONSTRAINT fk_unit_transfers_accepted_quote_id FOREIGN KEY (organization_id, accepted_quote_id) REFERENCES transfer_quotes (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quotes ADD CONSTRAINT fk_transfer_quotes_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quotes ADD CONSTRAINT fk_transfer_quotes_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quotes ADD CONSTRAINT fk_transfer_quotes_unit_transfer_id FOREIGN KEY (organization_id, unit_transfer_id, currency_code) REFERENCES unit_transfers (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quotes ADD CONSTRAINT fk_transfer_quotes_old_term_id FOREIGN KEY (organization_id, old_term_id, currency_code) REFERENCES lease_terms (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quotes ADD CONSTRAINT fk_transfer_quotes_new_term_id FOREIGN KEY (organization_id, new_term_id, currency_code) REFERENCES lease_terms (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quote_lines ADD CONSTRAINT fk_transfer_quote_lines_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quote_lines ADD CONSTRAINT fk_transfer_quote_lines_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE transfer_quote_lines ADD CONSTRAINT fk_transfer_quote_lines_transfer_quote_id FOREIGN KEY (organization_id, transfer_quote_id, currency_code) REFERENCES transfer_quotes (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_lease_id FOREIGN KEY (organization_id, lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_unit_assignment_id FOREIGN KEY (organization_id, unit_assignment_id, currency_code) REFERENCES unit_assignments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_unit_transfer_id FOREIGN KEY (organization_id, unit_transfer_id, currency_code) REFERENCES unit_transfers (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_inspection_document_id FOREIGN KEY (inspection_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_closeouts ADD CONSTRAINT fk_lease_closeouts_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE billing_runs ADD CONSTRAINT fk_billing_runs_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_lease_id FOREIGN KEY (organization_id, lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_unit_assignment_id FOREIGN KEY (organization_id, unit_assignment_id, currency_code) REFERENCES unit_assignments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_lease_term_id FOREIGN KEY (organization_id, lease_term_id, currency_code) REFERENCES lease_terms (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoices ADD CONSTRAINT fk_invoices_billing_run_id FOREIGN KEY (organization_id, billing_run_id) REFERENCES billing_runs (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoice_lines ADD CONSTRAINT fk_invoice_lines_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoice_lines ADD CONSTRAINT fk_invoice_lines_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE invoice_lines ADD CONSTRAINT fk_invoice_lines_invoice_id FOREIGN KEY (organization_id, invoice_id, currency_code) REFERENCES invoices (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_obligations ADD CONSTRAINT fk_payment_obligations_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_obligations ADD CONSTRAINT fk_payment_obligations_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_obligations ADD CONSTRAINT fk_payment_obligations_invoice_line_id FOREIGN KEY (organization_id, invoice_line_id, currency_code) REFERENCES invoice_lines (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_obligations ADD CONSTRAINT fk_payment_obligations_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_obligations ADD CONSTRAINT fk_payment_obligations_installment_milestone_id FOREIGN KEY (organization_id, installment_milestone_id, currency_code) REFERENCES installment_milestones (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_notes ADD CONSTRAINT fk_credit_notes_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_notes ADD CONSTRAINT fk_credit_notes_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_notes ADD CONSTRAINT fk_credit_notes_invoice_id FOREIGN KEY (organization_id, invoice_id, currency_code) REFERENCES invoices (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_notes ADD CONSTRAINT fk_credit_notes_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE obligation_adjustments ADD CONSTRAINT fk_obligation_adjustments_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE obligation_adjustments ADD CONSTRAINT fk_obligation_adjustments_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE obligation_adjustments ADD CONSTRAINT fk_obligation_adjustments_payment_obligation_id FOREIGN KEY (organization_id, payment_obligation_id, currency_code) REFERENCES payment_obligations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE obligation_adjustments ADD CONSTRAINT fk_obligation_adjustments_credit_note_id FOREIGN KEY (organization_id, credit_note_id, currency_code) REFERENCES credit_notes (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE obligation_adjustments ADD CONSTRAINT fk_obligation_adjustments_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE provider_accounts ADD CONSTRAINT fk_provider_accounts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE provider_accounts ADD CONSTRAINT fk_provider_accounts_provider_id FOREIGN KEY (provider_id) REFERENCES payment_providers (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE provider_accounts ADD CONSTRAINT fk_provider_accounts_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payout_accounts ADD CONSTRAINT fk_payout_accounts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payout_accounts ADD CONSTRAINT fk_payout_accounts_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payout_accounts ADD CONSTRAINT fk_payout_accounts_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_references ADD CONSTRAINT fk_collection_references_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_references ADD CONSTRAINT fk_collection_references_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_references ADD CONSTRAINT fk_collection_references_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_references ADD CONSTRAINT fk_collection_references_unit_assignment_id FOREIGN KEY (organization_id, unit_assignment_id, currency_code) REFERENCES unit_assignments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_references ADD CONSTRAINT fk_collection_references_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_invoice_id FOREIGN KEY (organization_id, invoice_id, currency_code) REFERENCES invoices (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_collection_reference_id FOREIGN KEY (organization_id, collection_reference_id, currency_code) REFERENCES collection_references (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_property_id FOREIGN KEY (organization_id, property_id, currency_code) REFERENCES properties (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_market_payment_capability_id FOREIGN KEY (market_payment_capability_id) REFERENCES market_payment_capabilities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_payout_route_id FOREIGN KEY (organization_id, payout_route_id, currency_code) REFERENCES property_payout_routes (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intents ADD CONSTRAINT fk_payment_intents_retry_of_intent_id FOREIGN KEY (organization_id, retry_of_intent_id, currency_code) REFERENCES payment_intents (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE provider_webhook_events ADD CONSTRAINT fk_provider_webhook_events_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE provider_webhook_events ADD CONSTRAINT fk_provider_webhook_events_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE provider_webhook_events ADD CONSTRAINT fk_provider_webhook_events_payload_document_id FOREIGN KEY (payload_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_property_id FOREIGN KEY (organization_id, property_id, currency_code) REFERENCES properties (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_payment_intent_id FOREIGN KEY (organization_id, payment_intent_id, currency_code) REFERENCES payment_intents (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_collection_reference_id FOREIGN KEY (organization_id, collection_reference_id, currency_code) REFERENCES collection_references (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_confirmation_event_id FOREIGN KEY (organization_id, confirmation_event_id) REFERENCES provider_webhook_events (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payments ADD CONSTRAINT fk_payments_matched_by_membership_id FOREIGN KEY (organization_id, matched_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_payment_id FOREIGN KEY (organization_id, payment_id) REFERENCES payments (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_from_property_id FOREIGN KEY (organization_id, from_property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_to_property_id FOREIGN KEY (organization_id, to_property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_from_tenant_profile_id FOREIGN KEY (organization_id, from_tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_to_tenant_profile_id FOREIGN KEY (organization_id, to_tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_actor_membership_id FOREIGN KEY (organization_id, actor_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_matching_events ADD CONSTRAINT fk_payment_matching_events_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_allocations ADD CONSTRAINT fk_payment_allocations_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_allocations ADD CONSTRAINT fk_payment_allocations_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_allocations ADD CONSTRAINT fk_payment_allocations_payment_id FOREIGN KEY (organization_id, payment_id, currency_code) REFERENCES payments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_allocations ADD CONSTRAINT fk_payment_allocations_payment_obligation_id FOREIGN KEY (organization_id, payment_obligation_id, currency_code) REFERENCES payment_obligations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_allocations ADD CONSTRAINT fk_payment_allocations_unit_transfer_id FOREIGN KEY (organization_id, unit_transfer_id, currency_code) REFERENCES unit_transfers (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_allocations ADD CONSTRAINT fk_payment_allocations_reverses_allocation_id FOREIGN KEY (organization_id, reverses_allocation_id, currency_code) REFERENCES payment_allocations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_reversals ADD CONSTRAINT fk_payment_reversals_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_reversals ADD CONSTRAINT fk_payment_reversals_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_reversals ADD CONSTRAINT fk_payment_reversals_payment_id FOREIGN KEY (organization_id, payment_id, currency_code) REFERENCES payments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_reversals ADD CONSTRAINT fk_payment_reversals_provider_event_id FOREIGN KEY (organization_id, provider_event_id) REFERENCES provider_webhook_events (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE receipts ADD CONSTRAINT fk_receipts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE receipts ADD CONSTRAINT fk_receipts_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE receipts ADD CONSTRAINT fk_receipts_payment_id FOREIGN KEY (organization_id, payment_id, currency_code) REFERENCES payments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE receipts ADD CONSTRAINT fk_receipts_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE receipts ADD CONSTRAINT fk_receipts_artifact_document_id FOREIGN KEY (artifact_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE receipts ADD CONSTRAINT fk_receipts_supersedes_receipt_id FOREIGN KEY (organization_id, supersedes_receipt_id) REFERENCES receipts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlements ADD CONSTRAINT fk_settlements_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlements ADD CONSTRAINT fk_settlements_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlements ADD CONSTRAINT fk_settlements_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlements ADD CONSTRAINT fk_settlements_payout_account_id FOREIGN KEY (organization_id, payout_account_id, currency_code) REFERENCES payout_accounts (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlements ADD CONSTRAINT fk_settlements_reconciled_by_membership_id FOREIGN KEY (organization_id, reconciled_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlement_items ADD CONSTRAINT fk_settlement_items_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlement_items ADD CONSTRAINT fk_settlement_items_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlement_items ADD CONSTRAINT fk_settlement_items_settlement_id FOREIGN KEY (organization_id, settlement_id, currency_code) REFERENCES settlements (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlement_items ADD CONSTRAINT fk_settlement_items_payment_id FOREIGN KEY (organization_id, payment_id, currency_code) REFERENCES payments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE settlement_items ADD CONSTRAINT fk_settlement_items_payment_reversal_id FOREIGN KEY (organization_id, payment_reversal_id, currency_code) REFERENCES payment_reversals (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payout_account_verifications ADD CONSTRAINT fk_payout_account_verifications_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payout_account_verifications ADD CONSTRAINT fk_payout_account_verifications_payout_account_id FOREIGN KEY (organization_id, payout_account_id) REFERENCES payout_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payout_account_verifications ADD CONSTRAINT fk_payout_account_verifications_reviewed_by_admin_id FOREIGN KEY (reviewed_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_blocks ADD CONSTRAINT fk_collection_blocks_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_blocks ADD CONSTRAINT fk_collection_blocks_property_id FOREIGN KEY (organization_id, property_id) REFERENCES properties (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_blocks ADD CONSTRAINT fk_collection_blocks_recorded_by_user_id FOREIGN KEY (recorded_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE collection_blocks ADD CONSTRAINT fk_collection_blocks_source_verification_application_id FOREIGN KEY (organization_id, source_verification_application_id) REFERENCES verification_applications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intent_targets ADD CONSTRAINT fk_payment_intent_targets_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intent_targets ADD CONSTRAINT fk_payment_intent_targets_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intent_targets ADD CONSTRAINT fk_payment_intent_targets_payment_intent_id FOREIGN KEY (organization_id, payment_intent_id, currency_code) REFERENCES payment_intents (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_intent_targets ADD CONSTRAINT fk_payment_intent_targets_payment_obligation_id FOREIGN KEY (organization_id, payment_obligation_id, currency_code) REFERENCES payment_obligations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE ledger_accounts ADD CONSTRAINT fk_ledger_accounts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE ledger_accounts ADD CONSTRAINT fk_ledger_accounts_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE ledger_accounts ADD CONSTRAINT fk_ledger_accounts_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE ledger_accounts ADD CONSTRAINT fk_ledger_accounts_lease_id FOREIGN KEY (organization_id, lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_payment_id FOREIGN KEY (organization_id, payment_id, currency_code) REFERENCES payments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_invoice_id FOREIGN KEY (organization_id, invoice_id, currency_code) REFERENCES invoices (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_settlement_id FOREIGN KEY (organization_id, settlement_id, currency_code) REFERENCES settlements (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_refund_id FOREIGN KEY (organization_id, refund_id, currency_code) REFERENCES refunds (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_unit_transfer_id FOREIGN KEY (organization_id, unit_transfer_id, currency_code) REFERENCES unit_transfers (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_reverses_journal_entry_id FOREIGN KEY (organization_id, reverses_journal_entry_id, currency_code) REFERENCES journal_entries (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_created_by_membership_id FOREIGN KEY (organization_id, created_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_postings ADD CONSTRAINT fk_journal_postings_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_postings ADD CONSTRAINT fk_journal_postings_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_postings ADD CONSTRAINT fk_journal_postings_journal_entry_id FOREIGN KEY (organization_id, journal_entry_id, currency_code) REFERENCES journal_entries (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE journal_postings ADD CONSTRAINT fk_journal_postings_ledger_account_id FOREIGN KEY (organization_id, ledger_account_id, currency_code) REFERENCES ledger_accounts (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_accounts ADD CONSTRAINT fk_deposit_accounts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_accounts ADD CONSTRAINT fk_deposit_accounts_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_accounts ADD CONSTRAINT fk_deposit_accounts_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_accounts ADD CONSTRAINT fk_deposit_accounts_lease_id FOREIGN KEY (organization_id, lease_id, currency_code) REFERENCES leases (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_accounts ADD CONSTRAINT fk_deposit_accounts_ledger_account_id FOREIGN KEY (organization_id, ledger_account_id, currency_code) REFERENCES ledger_accounts (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE refunds ADD CONSTRAINT fk_refunds_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE refunds ADD CONSTRAINT fk_refunds_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE refunds ADD CONSTRAINT fk_refunds_payment_id FOREIGN KEY (organization_id, payment_id, currency_code) REFERENCES payments (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE refunds ADD CONSTRAINT fk_refunds_deposit_account_id FOREIGN KEY (organization_id, deposit_account_id, currency_code) REFERENCES deposit_accounts (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE refunds ADD CONSTRAINT fk_refunds_provider_account_id FOREIGN KEY (organization_id, provider_account_id) REFERENCES provider_accounts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE refunds ADD CONSTRAINT fk_refunds_approved_by_membership_id FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_deposit_account_id FOREIGN KEY (organization_id, deposit_account_id, currency_code) REFERENCES deposit_accounts (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_source_allocation_id FOREIGN KEY (organization_id, source_allocation_id, currency_code) REFERENCES payment_allocations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_refund_id FOREIGN KEY (organization_id, refund_id, currency_code) REFERENCES refunds (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_unit_transfer_id FOREIGN KEY (organization_id, unit_transfer_id, currency_code) REFERENCES unit_transfers (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE deposit_movements ADD CONSTRAINT fk_deposit_movements_journal_entry_id FOREIGN KEY (organization_id, journal_entry_id, currency_code) REFERENCES journal_entries (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_verifications ADD CONSTRAINT fk_tenant_verifications_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_verifications ADD CONSTRAINT fk_tenant_verifications_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_verifications ADD CONSTRAINT fk_tenant_verifications_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_verifications ADD CONSTRAINT fk_tenant_verifications_reviewed_by_admin_id FOREIGN KEY (reviewed_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_policy_versions ADD CONSTRAINT fk_score_policy_versions_country_code FOREIGN KEY (country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_policy_versions ADD CONSTRAINT fk_score_policy_versions_approved_by_admin_id FOREIGN KEY (approved_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_rules ADD CONSTRAINT fk_score_rules_score_policy_version_id FOREIGN KEY (score_policy_version_id) REFERENCES score_policy_versions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_market_rules ADD CONSTRAINT fk_credit_market_rules_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_market_rules ADD CONSTRAINT fk_credit_market_rules_score_policy_version_id FOREIGN KEY (score_policy_version_id) REFERENCES score_policy_versions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_accounts ADD CONSTRAINT fk_credit_accounts_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_accounts ADD CONSTRAINT fk_credit_accounts_home_country_code FOREIGN KEY (home_country_code) REFERENCES countries (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_accounts ADD CONSTRAINT fk_credit_accounts_current_snapshot_id FOREIGN KEY (current_snapshot_id) REFERENCES score_snapshots (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycles ADD CONSTRAINT fk_credit_cycles_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycles ADD CONSTRAINT fk_credit_cycles_score_policy_version_id FOREIGN KEY (score_policy_version_id) REFERENCES score_policy_versions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycles ADD CONSTRAINT fk_credit_cycles_supersedes_cycle_id FOREIGN KEY (supersedes_cycle_id) REFERENCES credit_cycles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycles ADD CONSTRAINT fk_credit_cycles_outcome_rule_id FOREIGN KEY (outcome_rule_id) REFERENCES score_rules (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_inputs ADD CONSTRAINT fk_credit_cycle_inputs_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_inputs ADD CONSTRAINT fk_credit_cycle_inputs_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_inputs ADD CONSTRAINT fk_credit_cycle_inputs_credit_cycle_id FOREIGN KEY (credit_cycle_id) REFERENCES credit_cycles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_inputs ADD CONSTRAINT fk_credit_cycle_inputs_payment_obligation_id FOREIGN KEY (organization_id, payment_obligation_id, currency_code) REFERENCES payment_obligations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_inputs ADD CONSTRAINT fk_credit_cycle_inputs_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_input_payments ADD CONSTRAINT fk_credit_input_payments_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_input_payments ADD CONSTRAINT fk_credit_input_payments_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_input_payments ADD CONSTRAINT fk_credit_input_payments_credit_cycle_input_id FOREIGN KEY (organization_id, credit_cycle_input_id, currency_code) REFERENCES credit_cycle_inputs (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_input_payments ADD CONSTRAINT fk_credit_input_payments_payment_allocation_id FOREIGN KEY (organization_id, payment_allocation_id, currency_code) REFERENCES payment_allocations (organization_id, id, currency_code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_recalculation_runs ADD CONSTRAINT fk_credit_recalculation_runs_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_recalculation_runs ADD CONSTRAINT fk_credit_recalculation_runs_score_policy_version_id FOREIGN KEY (score_policy_version_id) REFERENCES score_policy_versions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_recalculation_runs ADD CONSTRAINT fk_credit_recalculation_runs_trigger_dispute_id FOREIGN KEY (trigger_dispute_id) REFERENCES credit_disputes (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_score_events ADD CONSTRAINT fk_credit_score_events_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_score_events ADD CONSTRAINT fk_credit_score_events_recalculation_run_id FOREIGN KEY (recalculation_run_id) REFERENCES credit_recalculation_runs (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_score_events ADD CONSTRAINT fk_credit_score_events_credit_cycle_id FOREIGN KEY (credit_cycle_id) REFERENCES credit_cycles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_score_events ADD CONSTRAINT fk_credit_score_events_score_rule_id FOREIGN KEY (score_rule_id) REFERENCES score_rules (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_snapshots ADD CONSTRAINT fk_score_snapshots_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_snapshots ADD CONSTRAINT fk_score_snapshots_score_policy_version_id FOREIGN KEY (score_policy_version_id) REFERENCES score_policy_versions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_snapshots ADD CONSTRAINT fk_score_snapshots_recalculation_run_id FOREIGN KEY (recalculation_run_id) REFERENCES credit_recalculation_runs (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE score_snapshots ADD CONSTRAINT fk_score_snapshots_last_event_id FOREIGN KEY (last_event_id) REFERENCES credit_score_events (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_disputes ADD CONSTRAINT fk_credit_disputes_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_disputes ADD CONSTRAINT fk_credit_disputes_credit_cycle_id FOREIGN KEY (credit_cycle_id) REFERENCES credit_cycles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_disputes ADD CONSTRAINT fk_credit_disputes_opened_by_user_id FOREIGN KEY (opened_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_disputes ADD CONSTRAINT fk_credit_disputes_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_disputes ADD CONSTRAINT fk_credit_disputes_reviewed_by_admin_id FOREIGN KEY (reviewed_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_disputes ADD CONSTRAINT fk_credit_disputes_resolution_document_id FOREIGN KEY (resolution_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_risk_flags ADD CONSTRAINT fk_credit_risk_flags_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_risk_flags ADD CONSTRAINT fk_credit_risk_flags_source_organization_id FOREIGN KEY (source_organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_risk_flags ADD CONSTRAINT fk_credit_risk_flags_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_risk_flags ADD CONSTRAINT fk_credit_risk_flags_raised_by_admin_id FOREIGN KEY (raised_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_risk_flags ADD CONSTRAINT fk_credit_risk_flags_resolved_by_admin_id FOREIGN KEY (resolved_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_exclusions ADD CONSTRAINT fk_credit_cycle_exclusions_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_exclusions ADD CONSTRAINT fk_credit_cycle_exclusions_credit_cycle_id FOREIGN KEY (credit_cycle_id) REFERENCES credit_cycles (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_cycle_exclusions ADD CONSTRAINT fk_credit_cycle_exclusions_collection_block_id FOREIGN KEY (organization_id, collection_block_id) REFERENCES collection_blocks (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_consents ADD CONSTRAINT fk_tenant_consents_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_consents ADD CONSTRAINT fk_tenant_consents_granted_by_user_id FOREIGN KEY (granted_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_consents ADD CONSTRAINT fk_tenant_consents_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE tenant_consents ADD CONSTRAINT fk_tenant_consents_report_recipient_id FOREIGN KEY (report_recipient_id) REFERENCES report_recipients (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_reports ADD CONSTRAINT fk_credit_reports_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_reports ADD CONSTRAINT fk_credit_reports_score_snapshot_id FOREIGN KEY (score_snapshot_id) REFERENCES score_snapshots (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_reports ADD CONSTRAINT fk_credit_reports_artifact_document_id FOREIGN KEY (artifact_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_reports ADD CONSTRAINT fk_credit_reports_supersedes_report_id FOREIGN KEY (supersedes_report_id) REFERENCES credit_reports (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_share_grants ADD CONSTRAINT fk_report_share_grants_credit_report_id FOREIGN KEY (credit_report_id) REFERENCES credit_reports (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_share_grants ADD CONSTRAINT fk_report_share_grants_tenant_consent_id FOREIGN KEY (tenant_consent_id) REFERENCES tenant_consents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_share_grants ADD CONSTRAINT fk_report_share_grants_created_by_user_id FOREIGN KEY (created_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_share_grants ADD CONSTRAINT fk_report_share_grants_report_recipient_id FOREIGN KEY (report_recipient_id) REFERENCES report_recipients (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_access_logs ADD CONSTRAINT fk_report_access_logs_report_share_grant_id FOREIGN KEY (report_share_grant_id) REFERENCES report_share_grants (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_access_logs ADD CONSTRAINT fk_report_access_logs_accessed_by_user_id FOREIGN KEY (accessed_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_access_logs ADD CONSTRAINT fk_report_access_logs_report_recipient_id FOREIGN KEY (report_recipient_id) REFERENCES report_recipients (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE document_access_grants ADD CONSTRAINT fk_document_access_grants_document_id FOREIGN KEY (document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE document_access_grants ADD CONSTRAINT fk_document_access_grants_grantee_user_id FOREIGN KEY (grantee_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE document_access_grants ADD CONSTRAINT fk_document_access_grants_tenant_consent_id FOREIGN KEY (tenant_consent_id) REFERENCES tenant_consents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE document_access_grants ADD CONSTRAINT fk_document_access_grants_report_recipient_id FOREIGN KEY (report_recipient_id) REFERENCES report_recipients (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE document_access_grants ADD CONSTRAINT fk_document_access_grants_verification_application_id FOREIGN KEY (verification_application_id) REFERENCES verification_applications (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_recipients ADD CONSTRAINT fk_report_recipients_tenant_identity_id FOREIGN KEY (tenant_identity_id) REFERENCES tenant_identities (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE report_recipients ADD CONSTRAINT fk_report_recipients_verified_user_id FOREIGN KEY (verified_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_cases ADD CONSTRAINT fk_credit_review_cases_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_cases ADD CONSTRAINT fk_credit_review_cases_credit_dispute_id FOREIGN KEY (credit_dispute_id) REFERENCES credit_disputes (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_cases ADD CONSTRAINT fk_credit_review_cases_credit_risk_flag_id FOREIGN KEY (credit_risk_flag_id) REFERENCES credit_risk_flags (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_cases ADD CONSTRAINT fk_credit_review_cases_opened_by_user_id FOREIGN KEY (opened_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_grants ADD CONSTRAINT fk_credit_review_access_grants_credit_review_case_id FOREIGN KEY (credit_review_case_id) REFERENCES credit_review_cases (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_grants ADD CONSTRAINT fk_credit_review_access_grants_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_grants ADD CONSTRAINT fk_credit_review_access_grants_reviewer_admin_id FOREIGN KEY (reviewer_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_grants ADD CONSTRAINT fk_credit_review_access_grants_approved_by_admin_id FOREIGN KEY (approved_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_logs ADD CONSTRAINT fk_credit_review_access_logs_credit_review_access_grant_id FOREIGN KEY (credit_review_access_grant_id) REFERENCES credit_review_access_grants (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_logs ADD CONSTRAINT fk_credit_review_access_logs_actor_admin_id FOREIGN KEY (actor_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE credit_review_access_logs ADD CONSTRAINT fk_credit_review_access_logs_credit_account_id FOREIGN KEY (credit_account_id) REFERENCES credit_accounts (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_payment_id FOREIGN KEY (organization_id, payment_id) REFERENCES payments (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_payment_obligation_id FOREIGN KEY (organization_id, payment_obligation_id) REFERENCES payment_obligations (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_opened_by_user_id FOREIGN KEY (opened_by_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE payment_disputes ADD CONSTRAINT fk_payment_disputes_reviewed_by_membership_id FOREIGN KEY (organization_id, reviewed_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verified_payment_date_corrections ADD CONSTRAINT fk_verified_payment_date_corrections_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verified_payment_date_corrections ADD CONSTRAINT fk_verified_payment_date_corrections_payment_id FOREIGN KEY (organization_id, payment_id) REFERENCES payments (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verified_payment_date_corrections ADD CONSTRAINT fk_verified_payment_date_corrections_payment_dispute_id FOREIGN KEY (organization_id, payment_dispute_id) REFERENCES payment_disputes (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verified_payment_date_corrections ADD CONSTRAINT fk_verified_payment_date_corrections_evidence_document_id FOREIGN KEY (evidence_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verified_payment_date_corrections ADD CONSTRAINT fk_verified_payment_date_corrections_approved_by_d1a7bc3f9f FOREIGN KEY (organization_id, approved_by_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_requests ADD CONSTRAINT fk_maintenance_requests_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_requests ADD CONSTRAINT fk_maintenance_requests_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_requests ADD CONSTRAINT fk_maintenance_requests_unit_assignment_id FOREIGN KEY (organization_id, unit_assignment_id) REFERENCES unit_assignments (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_requests ADD CONSTRAINT fk_maintenance_requests_assigned_membership_id FOREIGN KEY (organization_id, assigned_membership_id) REFERENCES organization_memberships (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_updates ADD CONSTRAINT fk_maintenance_updates_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_updates ADD CONSTRAINT fk_maintenance_updates_maintenance_request_id FOREIGN KEY (organization_id, maintenance_request_id) REFERENCES maintenance_requests (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_updates ADD CONSTRAINT fk_maintenance_updates_author_user_id FOREIGN KEY (author_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE maintenance_updates ADD CONSTRAINT fk_maintenance_updates_document_id FOREIGN KEY (document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notifications ADD CONSTRAINT fk_notifications_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notifications ADD CONSTRAINT fk_notifications_tenant_profile_id FOREIGN KEY (organization_id, tenant_profile_id) REFERENCES tenant_profiles (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notifications ADD CONSTRAINT fk_notifications_recipient_user_id FOREIGN KEY (recipient_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notifications ADD CONSTRAINT fk_notifications_template_id FOREIGN KEY (template_id) REFERENCES notification_templates (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notifications ADD CONSTRAINT fk_notifications_payment_obligation_id FOREIGN KEY (organization_id, payment_obligation_id) REFERENCES payment_obligations (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notifications ADD CONSTRAINT fk_notifications_receipt_id FOREIGN KEY (organization_id, receipt_id) REFERENCES receipts (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notification_attempts ADD CONSTRAINT fk_notification_attempts_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE notification_attempts ADD CONSTRAINT fk_notification_attempts_notification_id FOREIGN KEY (organization_id, notification_id) REFERENCES notifications (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_audit_logs ADD CONSTRAINT fk_organization_audit_logs_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_audit_logs ADD CONSTRAINT fk_organization_audit_logs_actor_user_id FOREIGN KEY (actor_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE organization_audit_logs ADD CONSTRAINT fk_organization_audit_logs_support_access_session_id FOREIGN KEY (organization_id, support_access_session_id) REFERENCES support_access_sessions (organization_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE outbox_events ADD CONSTRAINT fk_outbox_events_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE idempotency_keys ADD CONSTRAINT fk_idempotency_keys_organization_id FOREIGN KEY (organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE idempotency_keys ADD CONSTRAINT fk_idempotency_keys_actor_user_id FOREIGN KEY (actor_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE idempotency_keys ADD CONSTRAINT fk_idempotency_keys_response_document_id FOREIGN KEY (response_document_id) REFERENCES documents (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE referrals ADD CONSTRAINT fk_referrals_referrer_user_id FOREIGN KEY (referrer_user_id) REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE referrals ADD CONSTRAINT fk_referrals_referred_organization_id FOREIGN KEY (referred_organization_id) REFERENCES organizations (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE referral_rewards ADD CONSTRAINT fk_referral_rewards_currency_code FOREIGN KEY (currency_code) REFERENCES currencies (code) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE referral_rewards ADD CONSTRAINT fk_referral_rewards_referral_id FOREIGN KEY (referral_id) REFERENCES referrals (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE referral_rewards ADD CONSTRAINT fk_referral_rewards_approved_by_admin_id FOREIGN KEY (approved_by_admin_id) REFERENCES platform_admins (id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_evidence_documents ADD CONSTRAINT fk_verification_evidence_documents_revision_case FOREIGN KEY (organization_id, verification_application_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, verification_application_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_checks ADD CONSTRAINT fk_verification_checks_revision_case FOREIGN KEY (organization_id, verification_application_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, verification_application_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_decisions ADD CONSTRAINT fk_verification_decisions_revision_case FOREIGN KEY (organization_id, verification_application_id, revision_id) REFERENCES verification_evidence_revisions (organization_id, verification_application_id, id) ON DELETE RESTRICT DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE verification_applications ADD CONSTRAINT fk_current_revision_case FOREIGN KEY (organization_id,id,current_revision_id) REFERENCES verification_evidence_revisions (organization_id,verification_application_id,id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED;

CREATE UNIQUE INDEX ux_active_membership_role ON membership_roles (organization_id,membership_id,organization_role_id,access_scope,property_owner_id) NULLS NOT DISTINCT WHERE revoked_at IS NULL;

CREATE INDEX ix_tenant_identities_residency_country_code ON tenant_identities (residency_country_code);

CREATE INDEX ix_tenant_identities_merged_into_identity_id ON tenant_identities (merged_into_identity_id);

CREATE INDEX ix_documents_organization_id ON documents (organization_id);

CREATE INDEX ix_documents_tenant_identity_id ON documents (tenant_identity_id);

CREATE INDEX ix_documents_uploaded_by_user_id ON documents (uploaded_by_user_id);

CREATE INDEX ix_market_payment_capabilities_country_code ON market_payment_capabilities (country_code);

CREATE INDEX ix_market_payment_capabilities_currency_code ON market_payment_capabilities (currency_code);

CREATE INDEX ix_platform_admins_approved_by_admin_id ON platform_admins (approved_by_admin_id);

CREATE INDEX ix_platform_admin_role_assignments_platform_role_id ON platform_admin_role_assignments (platform_role_id);

CREATE INDEX ix_platform_audit_logs_organization_id_occurred_at ON platform_audit_logs (organization_id, occurred_at);

CREATE INDEX ix_platform_audit_logs_platform_admin_id ON platform_audit_logs (platform_admin_id);

CREATE INDEX ix_platform_audit_logs_organization_id_support_a_42ebcb7479 ON platform_audit_logs (organization_id, support_access_session_id);

CREATE INDEX ix_support_tickets_organization_id_opened_by_membership_id ON support_tickets (organization_id, opened_by_membership_id);

CREATE INDEX ix_support_tickets_assigned_admin_id ON support_tickets (assigned_admin_id);

CREATE INDEX ix_support_messages_organization_id_support_ticket_id ON support_messages (organization_id, support_ticket_id);

CREATE INDEX ix_support_messages_author_user_id ON support_messages (author_user_id);

CREATE INDEX ix_support_messages_attachment_document_id ON support_messages (attachment_document_id);

CREATE INDEX ix_support_access_sessions_organization_id_support_ticket_id ON support_access_sessions (organization_id, support_ticket_id);

CREATE INDEX ix_support_access_sessions_platform_admin_id ON support_access_sessions (platform_admin_id);

CREATE INDEX ix_support_access_sessions_organization_id_appro_ba916f2798 ON support_access_sessions (organization_id, approved_by_membership_id);

CREATE INDEX ix_platform_role_permissions_permission_id ON platform_role_permissions (permission_id);

CREATE INDEX ix_organizations_country_code ON organizations (country_code);

CREATE INDEX ix_organizations_default_currency_code ON organizations (default_currency_code);

CREATE INDEX ix_organizations_owner_user_id ON organizations (owner_user_id);

CREATE INDEX ix_organization_memberships_user_id ON organization_memberships (user_id);

CREATE INDEX ix_role_permissions_permission_id ON role_permissions (permission_id);

CREATE INDEX ix_membership_roles_organization_id_membership_id ON membership_roles (organization_id, membership_id);

CREATE INDEX ix_membership_roles_organization_id_organization_role_id ON membership_roles (organization_id, organization_role_id);

CREATE INDEX ix_membership_roles_organization_id_property_owner_id ON membership_roles (organization_id, property_owner_id);

CREATE INDEX ix_membership_roles_organization_id_granted_by_membership_id ON membership_roles (organization_id, granted_by_membership_id);

CREATE INDEX ix_organization_invitations_organization_id_orga_002dc05f77 ON organization_invitations (organization_id, organization_role_id);

CREATE INDEX ix_organization_invitations_organization_id_invi_3d7ce22449 ON organization_invitations (organization_id, invited_by_membership_id);

CREATE INDEX ix_organization_invitations_accepted_by_user_id ON organization_invitations (accepted_by_user_id);

CREATE INDEX ix_organization_invitations_organization_id_prop_69d3d81c01 ON organization_invitations (organization_id, property_owner_id);

CREATE INDEX ix_organization_status_history_changed_by_user_id ON organization_status_history (changed_by_user_id);

CREATE INDEX ix_organization_deletion_requests_organization_i_3109aa39c2 ON organization_deletion_requests (organization_id, requested_by_membership_id);

CREATE INDEX ix_organization_deletion_requests_reviewed_by_admin_id ON organization_deletion_requests (reviewed_by_admin_id);

CREATE INDEX ix_organization_invitation_properties_organizati_fc04b11ff4 ON organization_invitation_properties (organization_id, property_id);

CREATE INDEX ix_verification_applications_applicant_user_id ON verification_applications (applicant_user_id);

CREATE INDEX ix_verification_applications_organization_id_property_id ON verification_applications (organization_id, property_id);

CREATE INDEX ix_verification_applications_organization_id_man_c812044fe0 ON verification_applications (organization_id, management_agreement_id);

CREATE INDEX ix_verification_applications_country_code ON verification_applications (country_code);

CREATE INDEX ix_verification_applications_organization_id_cur_9f7a5c5806 ON verification_applications (organization_id, current_revision_id);

CREATE INDEX ix_verification_applications_assigned_reviewer_admin_id ON verification_applications (assigned_reviewer_admin_id);

CREATE INDEX ix_verification_evidence_revisions_submitted_by_user_id ON verification_evidence_revisions (submitted_by_user_id);

CREATE INDEX ix_verification_evidence_documents_organization__b5ac79e035 ON verification_evidence_documents (organization_id, verification_application_id);

CREATE INDEX ix_verification_evidence_documents_document_id ON verification_evidence_documents (document_id);

CREATE INDEX ix_verification_checks_organization_id_verificat_86b8a32875 ON verification_checks (organization_id, verification_application_id);

CREATE INDEX ix_verification_checks_organization_id_revision_id ON verification_checks (organization_id, revision_id);

CREATE INDEX ix_verification_checks_evidence_document_id ON verification_checks (evidence_document_id);

CREATE INDEX ix_verification_checks_performed_by_admin_id ON verification_checks (performed_by_admin_id);

CREATE INDEX ix_verification_decisions_organization_id_verifi_1dfd78fc44 ON verification_decisions (organization_id, verification_application_id);

CREATE INDEX ix_verification_decisions_organization_id_revision_id ON verification_decisions (organization_id, revision_id);

CREATE INDEX ix_verification_decisions_reviewer_admin_id ON verification_decisions (reviewer_admin_id);

CREATE INDEX ix_verification_application_events_organization__edd29224c2 ON verification_application_events (organization_id, verification_application_id);

CREATE INDEX ix_verification_application_events_organization__c25e8a515a ON verification_application_events (organization_id, revision_id);

CREATE INDEX ix_verification_application_events_actor_user_id ON verification_application_events (actor_user_id);

CREATE INDEX ix_plan_prices_currency_code ON plan_prices (currency_code);

CREATE INDEX ix_plan_prices_plan_id ON plan_prices (plan_id);

CREATE INDEX ix_plan_prices_country_code ON plan_prices (country_code);

CREATE INDEX ix_organization_subscriptions_currency_code ON organization_subscriptions (currency_code);

CREATE INDEX ix_organization_subscriptions_plan_price_id_currency_code ON organization_subscriptions (plan_price_id, currency_code);

CREATE INDEX ix_subscription_events_organization_id_subscription_id ON subscription_events (organization_id, subscription_id);

CREATE INDEX ix_subscription_events_previous_plan_price_id ON subscription_events (previous_plan_price_id);

CREATE INDEX ix_subscription_events_new_plan_price_id ON subscription_events (new_plan_price_id);

CREATE INDEX ix_subscription_invoices_currency_code ON subscription_invoices (currency_code);

CREATE INDEX ix_subscription_invoices_organization_id_subscri_685ed9c26d ON subscription_invoices (organization_id, subscription_id, currency_code);

CREATE INDEX ix_subscription_invoice_lines_currency_code ON subscription_invoice_lines (currency_code);

CREATE INDEX ix_subscription_invoice_lines_organization_id_su_195aafe065 ON subscription_invoice_lines (organization_id, subscription_invoice_id, currency_code);

CREATE INDEX ix_subscription_payments_currency_code ON subscription_payments (currency_code);

CREATE INDEX ix_subscription_payments_organization_id_subscri_1303a4375c ON subscription_payments (organization_id, subscription_invoice_id, currency_code);

CREATE INDEX ix_property_owners_contact_document_id ON property_owners (contact_document_id);

CREATE INDEX ix_properties_currency_code ON properties (currency_code);

CREATE INDEX ix_properties_country_code ON properties (country_code);

CREATE INDEX ix_property_ownerships_organization_id_property_id ON property_ownerships (organization_id, property_id);

CREATE INDEX ix_property_ownerships_organization_id_property_owner_id ON property_ownerships (organization_id, property_owner_id);

CREATE INDEX ix_property_access_grants_organization_id_grante_483f2cb1be ON property_access_grants (organization_id, granted_by_membership_id);

CREATE INDEX ix_property_access_grants_organization_id_membership_role_id ON property_access_grants (organization_id, membership_role_id);

CREATE INDEX ix_units_currency_code ON units (currency_code);

CREATE INDEX ix_units_organization_id_property_id_currency_code ON units (organization_id, property_id, currency_code);

CREATE INDEX ix_units_organization_id_unit_type_id ON units (organization_id, unit_type_id);

CREATE INDEX ix_unit_rates_currency_code ON unit_rates (currency_code);

CREATE INDEX ix_unit_rates_organization_id_unit_id_currency_code ON unit_rates (organization_id, unit_id, currency_code);

CREATE INDEX ix_property_payout_routes_currency_code ON property_payout_routes (currency_code);

CREATE INDEX ix_property_payout_routes_organization_id_proper_3fca9e299a ON property_payout_routes (organization_id, property_id, currency_code);

CREATE INDEX ix_property_payout_routes_organization_id_property_owner_id ON property_payout_routes (organization_id, property_owner_id);

CREATE INDEX ix_property_payout_routes_organization_id_payout_43c6c7002f ON property_payout_routes (organization_id, payout_account_id, currency_code);

CREATE INDEX ix_property_payout_routes_organization_id_approv_7018f9e87a ON property_payout_routes (organization_id, approved_by_membership_id);

CREATE INDEX ix_property_owner_memberships_organization_id_membership_id ON property_owner_memberships (organization_id, membership_id);

CREATE INDEX ix_property_owner_memberships_organization_id_ve_026e1cb00f ON property_owner_memberships (organization_id, verified_by_membership_id);

CREATE INDEX ix_management_agreements_organization_id_property_id ON management_agreements (organization_id, property_id);

CREATE INDEX ix_management_agreements_organization_id_property_owner_id ON management_agreements (organization_id, property_owner_id);

CREATE INDEX ix_management_agreements_mandate_document_id ON management_agreements (mandate_document_id);

CREATE INDEX ix_management_agreements_verified_by_admin_id ON management_agreements (verified_by_admin_id);

CREATE INDEX ix_management_agreement_events_organization_id_m_68f18e77dd ON management_agreement_events (organization_id, management_agreement_id);

CREATE INDEX ix_management_agreement_events_actor_user_id ON management_agreement_events (actor_user_id);

CREATE INDEX ix_tenant_profiles_tenant_identity_id ON tenant_profiles (tenant_identity_id);

CREATE INDEX ix_leases_currency_code ON leases (currency_code);

CREATE INDEX ix_leases_organization_id_previous_lease_id_currency_code ON leases (organization_id, previous_lease_id, currency_code);

CREATE INDEX ix_leases_accepted_document_id ON leases (accepted_document_id);

CREATE INDEX ix_leases_organization_id_property_id_currency_code ON leases (organization_id, property_id, currency_code);

CREATE INDEX ix_lease_parties_organization_id_lease_id ON lease_parties (organization_id, lease_id);

CREATE INDEX ix_lease_parties_organization_id_tenant_profile_id ON lease_parties (organization_id, tenant_profile_id);

CREATE INDEX ix_lease_terms_currency_code ON lease_terms (currency_code);

CREATE INDEX ix_lease_terms_organization_id_lease_id_currency_code ON lease_terms (organization_id, lease_id, currency_code);

CREATE INDEX ix_lease_terms_accepted_by_user_id ON lease_terms (accepted_by_user_id);

CREATE INDEX ix_unit_assignments_currency_code ON unit_assignments (currency_code);

CREATE INDEX ix_unit_assignments_organization_id_lease_id_currency_code ON unit_assignments (organization_id, lease_id, currency_code);

CREATE INDEX ix_unit_assignments_organization_id_unit_id_currency_code ON unit_assignments (organization_id, unit_id, currency_code);

CREATE INDEX ix_lease_invitations_organization_id_lease_id ON lease_invitations (organization_id, lease_id);

CREATE INDEX ix_lease_invitations_organization_id_tenant_profile_id ON lease_invitations (organization_id, tenant_profile_id);

CREATE INDEX ix_installment_plans_currency_code ON installment_plans (currency_code);

CREATE INDEX ix_installment_plans_organization_id_lease_term__2db5bd7998 ON installment_plans (organization_id, lease_term_id, currency_code);

CREATE INDEX ix_installment_plans_organization_id_tenant_profile_id ON installment_plans (organization_id, tenant_profile_id);

CREATE INDEX ix_installment_plans_accepted_by_user_id ON installment_plans (accepted_by_user_id);

CREATE INDEX ix_installment_plans_organization_id_approved_by_e5e6be9cd2 ON installment_plans (organization_id, approved_by_membership_id);

CREATE INDEX ix_installment_milestones_currency_code ON installment_milestones (currency_code);

CREATE INDEX ix_installment_milestones_organization_id_instal_4450865d44 ON installment_milestones (organization_id, installment_plan_id, currency_code);

CREATE INDEX ix_unit_transfers_currency_code ON unit_transfers (currency_code);

CREATE INDEX ix_unit_transfers_organization_id_tenant_profile_id ON unit_transfers (organization_id, tenant_profile_id);

CREATE INDEX ix_unit_transfers_organization_id_old_assignment_9614e9e7a0 ON unit_transfers (organization_id, old_assignment_id, currency_code);

CREATE INDEX ix_unit_transfers_organization_id_new_assignment_1c56be9365 ON unit_transfers (organization_id, new_assignment_id, currency_code);

CREATE INDEX ix_unit_transfers_organization_id_target_unit_id_85a660e058 ON unit_transfers (organization_id, target_unit_id, currency_code);

CREATE INDEX ix_unit_transfers_organization_id_approved_by_membership_id ON unit_transfers (organization_id, approved_by_membership_id);

CREATE INDEX ix_unit_transfers_accepted_by_user_id ON unit_transfers (accepted_by_user_id);

CREATE INDEX ix_unit_transfers_organization_id_accepted_quote_id ON unit_transfers (organization_id, accepted_quote_id);

CREATE INDEX ix_transfer_quotes_currency_code ON transfer_quotes (currency_code);

CREATE INDEX ix_transfer_quotes_organization_id_unit_transfer_7272504cd0 ON transfer_quotes (organization_id, unit_transfer_id, currency_code);

CREATE INDEX ix_transfer_quotes_organization_id_old_term_id_currency_code ON transfer_quotes (organization_id, old_term_id, currency_code);

CREATE INDEX ix_transfer_quotes_organization_id_new_term_id_currency_code ON transfer_quotes (organization_id, new_term_id, currency_code);

CREATE INDEX ix_transfer_quote_lines_currency_code ON transfer_quote_lines (currency_code);

CREATE INDEX ix_transfer_quote_lines_organization_id_transfer_1ee6ef64a5 ON transfer_quote_lines (organization_id, transfer_quote_id, currency_code);

CREATE INDEX ix_lease_closeouts_currency_code ON lease_closeouts (currency_code);

CREATE INDEX ix_lease_closeouts_organization_id_lease_id_currency_code ON lease_closeouts (organization_id, lease_id, currency_code);

CREATE INDEX ix_lease_closeouts_organization_id_unit_assignme_e636584e40 ON lease_closeouts (organization_id, unit_assignment_id, currency_code);

CREATE INDEX ix_lease_closeouts_organization_id_unit_transfer_b35016de6e ON lease_closeouts (organization_id, unit_transfer_id, currency_code);

CREATE INDEX ix_lease_closeouts_inspection_document_id ON lease_closeouts (inspection_document_id);

CREATE INDEX ix_lease_closeouts_organization_id_approved_by_membership_id ON lease_closeouts (organization_id, approved_by_membership_id);

CREATE INDEX ix_invoices_currency_code ON invoices (currency_code);

CREATE INDEX ix_invoices_organization_id_tenant_profile_id ON invoices (organization_id, tenant_profile_id);

CREATE INDEX ix_invoices_organization_id_lease_id_currency_code ON invoices (organization_id, lease_id, currency_code);

CREATE INDEX ix_invoices_organization_id_unit_assignment_id_currency_code ON invoices (organization_id, unit_assignment_id, currency_code);

CREATE INDEX ix_invoices_organization_id_lease_term_id_currency_code ON invoices (organization_id, lease_term_id, currency_code);

CREATE INDEX ix_invoices_organization_id_billing_run_id ON invoices (organization_id, billing_run_id);

CREATE INDEX ix_invoice_lines_currency_code ON invoice_lines (currency_code);

CREATE INDEX ix_invoice_lines_organization_id_invoice_id_currency_code ON invoice_lines (organization_id, invoice_id, currency_code);

CREATE INDEX ix_payment_obligations_organization_id_tenant_pr_0ac13feebe ON payment_obligations (organization_id, tenant_profile_id, due_at);

CREATE INDEX ix_payment_obligations_currency_code ON payment_obligations (currency_code);

CREATE INDEX ix_payment_obligations_organization_id_invoice_l_e11afc0dd7 ON payment_obligations (organization_id, invoice_line_id, currency_code);

CREATE INDEX ix_payment_obligations_organization_id_installme_7dd1d37dc9 ON payment_obligations (organization_id, installment_milestone_id, currency_code);

CREATE INDEX ix_credit_notes_currency_code ON credit_notes (currency_code);

CREATE INDEX ix_credit_notes_organization_id_invoice_id_currency_code ON credit_notes (organization_id, invoice_id, currency_code);

CREATE INDEX ix_credit_notes_organization_id_approved_by_membership_id ON credit_notes (organization_id, approved_by_membership_id);

CREATE INDEX ix_obligation_adjustments_currency_code ON obligation_adjustments (currency_code);

CREATE INDEX ix_obligation_adjustments_organization_id_paymen_8703bda0c0 ON obligation_adjustments (organization_id, payment_obligation_id, currency_code);

CREATE INDEX ix_obligation_adjustments_organization_id_credit_4bbc5a38c0 ON obligation_adjustments (organization_id, credit_note_id, currency_code);

CREATE INDEX ix_obligation_adjustments_organization_id_approv_b39add780c ON obligation_adjustments (organization_id, approved_by_membership_id);

CREATE INDEX ix_provider_accounts_country_code ON provider_accounts (country_code);

CREATE INDEX ix_payout_accounts_currency_code ON payout_accounts (currency_code);

CREATE INDEX ix_payout_accounts_organization_id_provider_account_id ON payout_accounts (organization_id, provider_account_id);

CREATE INDEX ix_collection_references_currency_code ON collection_references (currency_code);

CREATE INDEX ix_collection_references_organization_id_provider_account_id ON collection_references (organization_id, provider_account_id);

CREATE INDEX ix_collection_references_organization_id_unit_as_db3c6d1479 ON collection_references (organization_id, unit_assignment_id, currency_code);

CREATE INDEX ix_collection_references_organization_id_tenant_profile_id ON collection_references (organization_id, tenant_profile_id);

CREATE INDEX ix_payment_intents_currency_code ON payment_intents (currency_code);

CREATE INDEX ix_payment_intents_organization_id_provider_account_id ON payment_intents (organization_id, provider_account_id);

CREATE INDEX ix_payment_intents_organization_id_tenant_profile_id ON payment_intents (organization_id, tenant_profile_id);

CREATE INDEX ix_payment_intents_organization_id_invoice_id_currency_code ON payment_intents (organization_id, invoice_id, currency_code);

CREATE INDEX ix_payment_intents_organization_id_collection_re_bedac60b15 ON payment_intents (organization_id, collection_reference_id, currency_code);

CREATE INDEX ix_payment_intents_organization_id_property_id_currency_code ON payment_intents (organization_id, property_id, currency_code);

CREATE INDEX ix_payment_intents_market_payment_capability_id ON payment_intents (market_payment_capability_id);

CREATE INDEX ix_payment_intents_organization_id_payout_route__d21bd20fc9 ON payment_intents (organization_id, payout_route_id, currency_code);

CREATE INDEX ix_payment_intents_organization_id_retry_of_inte_df1d92e2f2 ON payment_intents (organization_id, retry_of_intent_id, currency_code);

CREATE INDEX ix_provider_webhook_events_organization_id_provi_2351105f3b ON provider_webhook_events (organization_id, provider_account_id);

CREATE INDEX ix_provider_webhook_events_payload_document_id ON provider_webhook_events (payload_document_id);

CREATE INDEX ix_payments_currency_code ON payments (currency_code);

CREATE INDEX ix_payments_organization_id_provider_account_id ON payments (organization_id, provider_account_id);

CREATE INDEX ix_payments_organization_id_property_id_currency_code ON payments (organization_id, property_id, currency_code);

CREATE INDEX ix_payments_organization_id_payment_intent_id_currency_code ON payments (organization_id, payment_intent_id, currency_code);

CREATE INDEX ix_payments_organization_id_collection_reference_0aa3889c41 ON payments (organization_id, collection_reference_id, currency_code);

CREATE INDEX ix_payments_organization_id_tenant_profile_id ON payments (organization_id, tenant_profile_id);

CREATE INDEX ix_payments_organization_id_confirmation_event_id ON payments (organization_id, confirmation_event_id);

CREATE INDEX ix_payments_organization_id_matched_by_membership_id ON payments (organization_id, matched_by_membership_id);

CREATE INDEX ix_payment_matching_events_organization_id_payment_id ON payment_matching_events (organization_id, payment_id);

CREATE INDEX ix_payment_matching_events_organization_id_from_property_id ON payment_matching_events (organization_id, from_property_id);

CREATE INDEX ix_payment_matching_events_organization_id_to_property_id ON payment_matching_events (organization_id, to_property_id);

CREATE INDEX ix_payment_matching_events_organization_id_from__a59c472229 ON payment_matching_events (organization_id, from_tenant_profile_id);

CREATE INDEX ix_payment_matching_events_organization_id_to_te_6408747252 ON payment_matching_events (organization_id, to_tenant_profile_id);

CREATE INDEX ix_payment_matching_events_organization_id_actor_4053a05c35 ON payment_matching_events (organization_id, actor_membership_id);

CREATE INDEX ix_payment_matching_events_evidence_document_id ON payment_matching_events (evidence_document_id);

CREATE INDEX ix_payment_allocations_currency_code ON payment_allocations (currency_code);

CREATE INDEX ix_payment_allocations_organization_id_payment_i_c0292bdae4 ON payment_allocations (organization_id, payment_id, currency_code);

CREATE INDEX ix_payment_allocations_organization_id_payment_o_9f3daa0c2a ON payment_allocations (organization_id, payment_obligation_id, currency_code);

CREATE INDEX ix_payment_allocations_organization_id_unit_tran_f1bf3fcd88 ON payment_allocations (organization_id, unit_transfer_id, currency_code);

CREATE INDEX ix_payment_allocations_organization_id_reverses__64b8974427 ON payment_allocations (organization_id, reverses_allocation_id, currency_code);

CREATE INDEX ix_payment_reversals_currency_code ON payment_reversals (currency_code);

CREATE INDEX ix_payment_reversals_organization_id_payment_id__4948f0ad3a ON payment_reversals (organization_id, payment_id, currency_code);

CREATE INDEX ix_receipts_currency_code ON receipts (currency_code);

CREATE INDEX ix_receipts_organization_id_payment_id_currency_code ON receipts (organization_id, payment_id, currency_code);

CREATE INDEX ix_receipts_organization_id_tenant_profile_id ON receipts (organization_id, tenant_profile_id);

CREATE INDEX ix_receipts_artifact_document_id ON receipts (artifact_document_id);

CREATE INDEX ix_receipts_organization_id_supersedes_receipt_id ON receipts (organization_id, supersedes_receipt_id);

CREATE INDEX ix_settlements_currency_code ON settlements (currency_code);

CREATE INDEX ix_settlements_organization_id_provider_account_id ON settlements (organization_id, provider_account_id);

CREATE INDEX ix_settlements_organization_id_payout_account_id_9768c32c3d ON settlements (organization_id, payout_account_id, currency_code);

CREATE INDEX ix_settlements_organization_id_reconciled_by_membership_id ON settlements (organization_id, reconciled_by_membership_id);

CREATE INDEX ix_settlement_items_currency_code ON settlement_items (currency_code);

CREATE INDEX ix_settlement_items_organization_id_settlement_i_8ff18fba6f ON settlement_items (organization_id, settlement_id, currency_code);

CREATE INDEX ix_settlement_items_organization_id_payment_id_currency_code ON settlement_items (organization_id, payment_id, currency_code);

CREATE INDEX ix_settlement_items_organization_id_payment_reve_ee45074192 ON settlement_items (organization_id, payment_reversal_id, currency_code);

CREATE INDEX ix_payout_account_verifications_organization_id__8b91392029 ON payout_account_verifications (organization_id, payout_account_id);

CREATE INDEX ix_payout_account_verifications_reviewed_by_admin_id ON payout_account_verifications (reviewed_by_admin_id);

CREATE INDEX ix_collection_blocks_organization_id_property_id ON collection_blocks (organization_id, property_id);

CREATE INDEX ix_collection_blocks_recorded_by_user_id ON collection_blocks (recorded_by_user_id);

CREATE INDEX ix_collection_blocks_organization_id_source_veri_dbeccbe3dc ON collection_blocks (organization_id, source_verification_application_id);

CREATE INDEX ix_payment_intent_targets_currency_code ON payment_intent_targets (currency_code);

CREATE INDEX ix_payment_intent_targets_organization_id_paymen_8851a2b9a2 ON payment_intent_targets (organization_id, payment_intent_id, currency_code);

CREATE INDEX ix_payment_intent_targets_organization_id_paymen_1350ec43fe ON payment_intent_targets (organization_id, payment_obligation_id, currency_code);

CREATE INDEX ix_ledger_accounts_currency_code ON ledger_accounts (currency_code);

CREATE INDEX ix_ledger_accounts_organization_id_tenant_profile_id ON ledger_accounts (organization_id, tenant_profile_id);

CREATE INDEX ix_ledger_accounts_organization_id_lease_id_currency_code ON ledger_accounts (organization_id, lease_id, currency_code);

CREATE INDEX ix_journal_entries_currency_code ON journal_entries (currency_code);

CREATE INDEX ix_journal_entries_organization_id_payment_id_currency_code ON journal_entries (organization_id, payment_id, currency_code);

CREATE INDEX ix_journal_entries_organization_id_invoice_id_currency_code ON journal_entries (organization_id, invoice_id, currency_code);

CREATE INDEX ix_journal_entries_organization_id_settlement_id_f5045af894 ON journal_entries (organization_id, settlement_id, currency_code);

CREATE INDEX ix_journal_entries_organization_id_refund_id_currency_code ON journal_entries (organization_id, refund_id, currency_code);

CREATE INDEX ix_journal_entries_organization_id_unit_transfer_2be2a33910 ON journal_entries (organization_id, unit_transfer_id, currency_code);

CREATE INDEX ix_journal_entries_organization_id_reverses_jour_e24c87d081 ON journal_entries (organization_id, reverses_journal_entry_id, currency_code);

CREATE INDEX ix_journal_entries_organization_id_created_by_membership_id ON journal_entries (organization_id, created_by_membership_id);

CREATE INDEX ix_journal_postings_currency_code ON journal_postings (currency_code);

CREATE INDEX ix_journal_postings_organization_id_journal_entr_695c0b40e4 ON journal_postings (organization_id, journal_entry_id, currency_code);

CREATE INDEX ix_journal_postings_organization_id_ledger_accou_24be228651 ON journal_postings (organization_id, ledger_account_id, currency_code);

CREATE INDEX ix_deposit_accounts_currency_code ON deposit_accounts (currency_code);

CREATE INDEX ix_deposit_accounts_organization_id_lease_id_currency_code ON deposit_accounts (organization_id, lease_id, currency_code);

CREATE INDEX ix_deposit_accounts_organization_id_ledger_accou_a9caecc002 ON deposit_accounts (organization_id, ledger_account_id, currency_code);

CREATE INDEX ix_refunds_currency_code ON refunds (currency_code);

CREATE INDEX ix_refunds_organization_id_payment_id_currency_code ON refunds (organization_id, payment_id, currency_code);

CREATE INDEX ix_refunds_organization_id_deposit_account_id_currency_code ON refunds (organization_id, deposit_account_id, currency_code);

CREATE INDEX ix_refunds_organization_id_provider_account_id ON refunds (organization_id, provider_account_id);

CREATE INDEX ix_refunds_organization_id_approved_by_membership_id ON refunds (organization_id, approved_by_membership_id);

CREATE INDEX ix_deposit_movements_currency_code ON deposit_movements (currency_code);

CREATE INDEX ix_deposit_movements_organization_id_deposit_acc_c81fbe0021 ON deposit_movements (organization_id, deposit_account_id, currency_code);

CREATE INDEX ix_deposit_movements_organization_id_source_allo_208a1dc427 ON deposit_movements (organization_id, source_allocation_id, currency_code);

CREATE INDEX ix_deposit_movements_organization_id_refund_id_currency_code ON deposit_movements (organization_id, refund_id, currency_code);

CREATE INDEX ix_deposit_movements_organization_id_unit_transf_9efea61494 ON deposit_movements (organization_id, unit_transfer_id, currency_code);

CREATE INDEX ix_deposit_movements_organization_id_journal_ent_02c0054009 ON deposit_movements (organization_id, journal_entry_id, currency_code);

CREATE INDEX ix_tenant_verifications_tenant_identity_id ON tenant_verifications (tenant_identity_id);

CREATE INDEX ix_tenant_verifications_country_code ON tenant_verifications (country_code);

CREATE INDEX ix_tenant_verifications_evidence_document_id ON tenant_verifications (evidence_document_id);

CREATE INDEX ix_tenant_verifications_reviewed_by_admin_id ON tenant_verifications (reviewed_by_admin_id);

CREATE INDEX ix_score_policy_versions_country_code ON score_policy_versions (country_code);

CREATE INDEX ix_score_policy_versions_approved_by_admin_id ON score_policy_versions (approved_by_admin_id);

CREATE INDEX ix_credit_market_rules_currency_code ON credit_market_rules (currency_code);

CREATE INDEX ix_credit_accounts_home_country_code ON credit_accounts (home_country_code);

CREATE INDEX ix_credit_accounts_current_snapshot_id ON credit_accounts (current_snapshot_id);

CREATE INDEX ix_credit_cycles_score_policy_version_id ON credit_cycles (score_policy_version_id);

CREATE INDEX ix_credit_cycles_supersedes_cycle_id ON credit_cycles (supersedes_cycle_id);

CREATE INDEX ix_credit_cycles_outcome_rule_id ON credit_cycles (outcome_rule_id);

CREATE INDEX ix_credit_cycle_inputs_currency_code ON credit_cycle_inputs (currency_code);

CREATE INDEX ix_credit_cycle_inputs_credit_cycle_id ON credit_cycle_inputs (credit_cycle_id);

CREATE INDEX ix_credit_cycle_inputs_organization_id_payment_o_c90711495c ON credit_cycle_inputs (organization_id, payment_obligation_id, currency_code);

CREATE INDEX ix_credit_cycle_inputs_organization_id_tenant_profile_id ON credit_cycle_inputs (organization_id, tenant_profile_id);

CREATE INDEX ix_credit_input_payments_currency_code ON credit_input_payments (currency_code);

CREATE INDEX ix_credit_input_payments_organization_id_credit__59699316b2 ON credit_input_payments (organization_id, credit_cycle_input_id, currency_code);

CREATE INDEX ix_credit_input_payments_organization_id_payment_1c7813ef00 ON credit_input_payments (organization_id, payment_allocation_id, currency_code);

CREATE INDEX ix_credit_recalculation_runs_credit_account_id ON credit_recalculation_runs (credit_account_id);

CREATE INDEX ix_credit_recalculation_runs_score_policy_version_id ON credit_recalculation_runs (score_policy_version_id);

CREATE INDEX ix_credit_recalculation_runs_trigger_dispute_id ON credit_recalculation_runs (trigger_dispute_id);

CREATE INDEX ix_credit_score_events_credit_account_id ON credit_score_events (credit_account_id);

CREATE INDEX ix_credit_score_events_credit_cycle_id ON credit_score_events (credit_cycle_id);

CREATE INDEX ix_credit_score_events_score_rule_id ON credit_score_events (score_rule_id);

CREATE INDEX ix_score_snapshots_credit_account_id ON score_snapshots (credit_account_id);

CREATE INDEX ix_score_snapshots_score_policy_version_id ON score_snapshots (score_policy_version_id);

CREATE INDEX ix_score_snapshots_recalculation_run_id ON score_snapshots (recalculation_run_id);

CREATE INDEX ix_score_snapshots_last_event_id ON score_snapshots (last_event_id);

CREATE INDEX ix_credit_disputes_credit_account_id ON credit_disputes (credit_account_id);

CREATE INDEX ix_credit_disputes_credit_cycle_id ON credit_disputes (credit_cycle_id);

CREATE INDEX ix_credit_disputes_opened_by_user_id ON credit_disputes (opened_by_user_id);

CREATE INDEX ix_credit_disputes_evidence_document_id ON credit_disputes (evidence_document_id);

CREATE INDEX ix_credit_disputes_reviewed_by_admin_id ON credit_disputes (reviewed_by_admin_id);

CREATE INDEX ix_credit_disputes_resolution_document_id ON credit_disputes (resolution_document_id);

CREATE INDEX ix_credit_risk_flags_credit_account_id ON credit_risk_flags (credit_account_id);

CREATE INDEX ix_credit_risk_flags_source_organization_id ON credit_risk_flags (source_organization_id);

CREATE INDEX ix_credit_risk_flags_evidence_document_id ON credit_risk_flags (evidence_document_id);

CREATE INDEX ix_credit_risk_flags_raised_by_admin_id ON credit_risk_flags (raised_by_admin_id);

CREATE INDEX ix_credit_risk_flags_resolved_by_admin_id ON credit_risk_flags (resolved_by_admin_id);

CREATE INDEX ix_credit_cycle_exclusions_credit_cycle_id ON credit_cycle_exclusions (credit_cycle_id);

CREATE INDEX ix_credit_cycle_exclusions_organization_id_colle_898044a4e0 ON credit_cycle_exclusions (organization_id, collection_block_id);

CREATE INDEX ix_tenant_consents_tenant_identity_id ON tenant_consents (tenant_identity_id);

CREATE INDEX ix_tenant_consents_granted_by_user_id ON tenant_consents (granted_by_user_id);

CREATE INDEX ix_tenant_consents_evidence_document_id ON tenant_consents (evidence_document_id);

CREATE INDEX ix_tenant_consents_report_recipient_id ON tenant_consents (report_recipient_id);

CREATE INDEX ix_credit_reports_tenant_identity_id ON credit_reports (tenant_identity_id);

CREATE INDEX ix_credit_reports_score_snapshot_id ON credit_reports (score_snapshot_id);

CREATE INDEX ix_credit_reports_artifact_document_id ON credit_reports (artifact_document_id);

CREATE INDEX ix_credit_reports_supersedes_report_id ON credit_reports (supersedes_report_id);

CREATE INDEX ix_report_share_grants_credit_report_id ON report_share_grants (credit_report_id);

CREATE INDEX ix_report_share_grants_tenant_consent_id ON report_share_grants (tenant_consent_id);

CREATE INDEX ix_report_share_grants_created_by_user_id ON report_share_grants (created_by_user_id);

CREATE INDEX ix_report_share_grants_report_recipient_id ON report_share_grants (report_recipient_id);

CREATE INDEX ix_report_access_logs_report_share_grant_id ON report_access_logs (report_share_grant_id);

CREATE INDEX ix_report_access_logs_accessed_by_user_id ON report_access_logs (accessed_by_user_id);

CREATE INDEX ix_report_access_logs_report_recipient_id ON report_access_logs (report_recipient_id);

CREATE INDEX ix_document_access_grants_document_id ON document_access_grants (document_id);

CREATE INDEX ix_document_access_grants_grantee_user_id ON document_access_grants (grantee_user_id);

CREATE INDEX ix_document_access_grants_tenant_consent_id ON document_access_grants (tenant_consent_id);

CREATE INDEX ix_document_access_grants_report_recipient_id ON document_access_grants (report_recipient_id);

CREATE INDEX ix_document_access_grants_verification_application_id ON document_access_grants (verification_application_id);

CREATE INDEX ix_report_recipients_tenant_identity_id ON report_recipients (tenant_identity_id);

CREATE INDEX ix_report_recipients_verified_user_id ON report_recipients (verified_user_id);

CREATE INDEX ix_credit_review_cases_credit_account_id ON credit_review_cases (credit_account_id);

CREATE INDEX ix_credit_review_cases_credit_dispute_id ON credit_review_cases (credit_dispute_id);

CREATE INDEX ix_credit_review_cases_credit_risk_flag_id ON credit_review_cases (credit_risk_flag_id);

CREATE INDEX ix_credit_review_cases_opened_by_user_id ON credit_review_cases (opened_by_user_id);

CREATE INDEX ix_credit_review_access_grants_credit_review_case_id ON credit_review_access_grants (credit_review_case_id);

CREATE INDEX ix_credit_review_access_grants_credit_account_id ON credit_review_access_grants (credit_account_id);

CREATE INDEX ix_credit_review_access_grants_reviewer_admin_id ON credit_review_access_grants (reviewer_admin_id);

CREATE INDEX ix_credit_review_access_grants_approved_by_admin_id ON credit_review_access_grants (approved_by_admin_id);

CREATE INDEX ix_credit_review_access_logs_credit_review_access_grant_id ON credit_review_access_logs (credit_review_access_grant_id);

CREATE INDEX ix_credit_review_access_logs_actor_admin_id ON credit_review_access_logs (actor_admin_id);

CREATE INDEX ix_credit_review_access_logs_credit_account_id ON credit_review_access_logs (credit_account_id);

CREATE INDEX ix_payment_disputes_organization_id_tenant_profile_id ON payment_disputes (organization_id, tenant_profile_id);

CREATE INDEX ix_payment_disputes_organization_id_payment_id ON payment_disputes (organization_id, payment_id);

CREATE INDEX ix_payment_disputes_organization_id_payment_obligation_id ON payment_disputes (organization_id, payment_obligation_id);

CREATE INDEX ix_payment_disputes_opened_by_user_id ON payment_disputes (opened_by_user_id);

CREATE INDEX ix_payment_disputes_evidence_document_id ON payment_disputes (evidence_document_id);

CREATE INDEX ix_payment_disputes_organization_id_reviewed_by__0447ba0530 ON payment_disputes (organization_id, reviewed_by_membership_id);

CREATE INDEX ix_verified_payment_date_corrections_organizatio_2db5fbd7c3 ON verified_payment_date_corrections (organization_id, payment_id);

CREATE INDEX ix_verified_payment_date_corrections_organizatio_14c6c5176d ON verified_payment_date_corrections (organization_id, payment_dispute_id);

CREATE INDEX ix_verified_payment_date_corrections_evidence_document_id ON verified_payment_date_corrections (evidence_document_id);

CREATE INDEX ix_verified_payment_date_corrections_organizatio_12f6795c78 ON verified_payment_date_corrections (organization_id, approved_by_membership_id);

CREATE INDEX ix_maintenance_requests_organization_id_tenant_profile_id ON maintenance_requests (organization_id, tenant_profile_id);

CREATE INDEX ix_maintenance_requests_organization_id_unit_assignment_id ON maintenance_requests (organization_id, unit_assignment_id);

CREATE INDEX ix_maintenance_requests_organization_id_assigned_9b036d8800 ON maintenance_requests (organization_id, assigned_membership_id);

CREATE INDEX ix_maintenance_updates_organization_id_maintenan_e241abfb30 ON maintenance_updates (organization_id, maintenance_request_id);

CREATE INDEX ix_maintenance_updates_author_user_id ON maintenance_updates (author_user_id);

CREATE INDEX ix_maintenance_updates_document_id ON maintenance_updates (document_id);

CREATE INDEX ix_notifications_organization_id_tenant_profile_id ON notifications (organization_id, tenant_profile_id);

CREATE INDEX ix_notifications_recipient_user_id ON notifications (recipient_user_id);

CREATE INDEX ix_notifications_template_id ON notifications (template_id);

CREATE INDEX ix_notifications_organization_id_payment_obligation_id ON notifications (organization_id, payment_obligation_id);

CREATE INDEX ix_notifications_organization_id_receipt_id ON notifications (organization_id, receipt_id);

CREATE INDEX ix_organization_audit_logs_organization_id_occurred_at ON organization_audit_logs (organization_id, occurred_at);

CREATE INDEX ix_organization_audit_logs_actor_user_id ON organization_audit_logs (actor_user_id);

CREATE INDEX ix_organization_audit_logs_organization_id_suppo_202fb722eb ON organization_audit_logs (organization_id, support_access_session_id);

CREATE INDEX ix_outbox_events_organization_id ON outbox_events (organization_id);

CREATE INDEX ix_idempotency_keys_actor_user_id ON idempotency_keys (actor_user_id);

CREATE INDEX ix_idempotency_keys_response_document_id ON idempotency_keys (response_document_id);

CREATE INDEX ix_referrals_referrer_user_id ON referrals (referrer_user_id);

CREATE INDEX ix_referral_rewards_currency_code ON referral_rewards (currency_code);

CREATE INDEX ix_referral_rewards_referral_id ON referral_rewards (referral_id);

CREATE INDEX ix_referral_rewards_approved_by_admin_id ON referral_rewards (approved_by_admin_id);

CREATE UNIQUE INDEX ux_current_subscription ON organization_subscriptions (organization_id) WHERE ended_at IS NULL;

CREATE UNIQUE INDEX ux_canonical_credit_cycle ON credit_cycles (credit_account_id, period_start) WHERE superseded_at IS NULL;

ALTER TABLE unit_assignments ADD CONSTRAINT no_overlapping_unit_assignments EXCLUDE USING gist (organization_id WITH =, unit_id WITH =, daterange(starts_on, ends_on, '[)') WITH &&) WHERE (status IN ('reserved','active','ended')) DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_terms ADD CONSTRAINT no_overlapping_accepted_terms EXCLUDE USING gist (organization_id WITH =, lease_id WITH =, daterange(valid_from, valid_until, '[)') WITH &&) WHERE (accepted_at IS NOT NULL) DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE unit_rates ADD CONSTRAINT no_overlapping_unit_rates EXCLUDE USING gist (organization_id WITH =, unit_id WITH =, daterange(valid_from, valid_until, '[)') WITH &&) DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE lease_parties ADD CONSTRAINT no_duplicate_overlapping_lease_party EXCLUDE USING gist (organization_id WITH =, lease_id WITH =, tenant_profile_id WITH =, daterange(starts_on, ends_on, '[)') WITH &&) DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE property_ownerships ADD CONSTRAINT no_duplicate_overlapping_owner EXCLUDE USING gist (organization_id WITH =, property_id WITH =, property_owner_id WITH =, daterange(starts_on, ends_on, '[)') WITH &&) DEFERRABLE INITIALLY IMMEDIATE;

CREATE UNIQUE INDEX ux_provider_refund_reference ON refunds(provider_account_id,provider_refund_reference) WHERE provider_refund_reference IS NOT NULL;
