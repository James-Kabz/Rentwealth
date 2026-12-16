-- RentWealth production schema proposal, PostgreSQL 17+. Generated from model.py.

-- Fresh database only. Never run over an existing production schema.

BEGIN;

CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE countries (
    code char(2) NOT NULL PRIMARY KEY,
    name text NOT NULL,
    default_timezone text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE countries IS 'Country reference; market rules are not hard-coded to Kenya.';

CREATE TABLE currencies (
    code char(3) NOT NULL PRIMARY KEY,
    name text NOT NULL,
    minor_unit_exponent smallint NOT NULL CHECK (minor_unit_exponent BETWEEN 0 AND 4),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE currencies IS 'ISO currency and minor-unit exponent; all money uses integers.';

CREATE TABLE users (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    email text UNIQUE,
    phone_e164 varchar(32) UNIQUE,
    password_hash text,
    display_name text NOT NULL,
    email_verified_at timestamptz,
    phone_verified_at timestamptz,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('invited','active','locked','closed')),
    mfa_secret_ref text,
    last_login_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (email IS NOT NULL OR phone_e164 IS NOT NULL)
);

COMMENT ON TABLE users IS 'Authentication identity; a user can join several organizations.';

CREATE TABLE tenant_identities (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id uuid UNIQUE,
    public_tenant_number text NOT NULL UNIQUE,
    legal_name_ciphertext text NOT NULL,
    identity_fingerprint_hash text UNIQUE,
    residency_country_code char(2) NOT NULL,
    verification_status text NOT NULL DEFAULT 'unverified' CHECK (verification_status IN ('unverified','pending','verified','rejected','expired')),
    merged_into_identity_id uuid,
    merged_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (merged_into_identity_id IS NULL OR merged_into_identity_id <> id)
);

COMMENT ON TABLE tenant_identities IS 'Permanent, private tenant identity. Moving never replaces this ID.';

CREATE TABLE documents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid,
    tenant_identity_id uuid,
    uploaded_by_user_id uuid NOT NULL,
    storage_key text NOT NULL UNIQUE,
    sha256 char(64) NOT NULL,
    mime_type text NOT NULL,
    document_type text NOT NULL,
    encryption_key_ref text NOT NULL,
    retention_until date,
    deleted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE documents IS 'Encrypted private object reference; never public document URLs or raw IDs in logs.';

CREATE TABLE payment_providers (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    code text NOT NULL UNIQUE,
    display_name text NOT NULL,
    adapter_key text NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE payment_providers IS 'Provider adapter registry; Paystack is the initial adapter.';

CREATE TABLE market_payment_capabilities (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    provider_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    currency_code char(3) NOT NULL,
    channel text NOT NULL,
    status text NOT NULL DEFAULT 'disabled' CHECK (status IN ('disabled','testing','approved','suspended')),
    supports_refunds boolean NOT NULL DEFAULT false,
    supports_direct_settlement boolean NOT NULL DEFAULT false,
    approved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_id, country_code, currency_code, channel)
);

COMMENT ON TABLE market_payment_capabilities IS 'Approved provider-country-currency-channel combinations; no universal Paystack assumption.';

CREATE TABLE platform_roles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    code text NOT NULL UNIQUE,
    name text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE platform_roles IS 'Internal platform role definitions.';

CREATE TABLE platform_admins (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id uuid NOT NULL UNIQUE,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','disabled')),
    approved_by_admin_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE platform_admins IS 'Approved platform staff accounts.';

CREATE TABLE platform_admin_role_assignments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    platform_admin_id uuid NOT NULL,
    platform_role_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    revoked_at timestamptz,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (platform_admin_id, platform_role_id)
);

COMMENT ON TABLE platform_admin_role_assignments IS 'Many platform roles per administrator.';

CREATE TABLE platform_audit_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    platform_admin_id uuid,
    organization_id uuid,
    support_access_session_id uuid,
    action text NOT NULL,
    subject_type text NOT NULL,
    subject_id uuid,
    request_id uuid NOT NULL,
    redacted_context jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE platform_audit_logs IS 'Append-only platform audit envelope; subject IDs are audit references, not ownership.';

CREATE TABLE support_tickets (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    opened_by_membership_id uuid NOT NULL,
    assigned_admin_id uuid,
    subject text NOT NULL,
    status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','in_progress','waiting','resolved','closed')),
    priority text NOT NULL DEFAULT 'normal' CHECK (priority IN ('low','normal','high','urgent')),
    closed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE support_tickets IS 'Organization support cases, separate from tenant maintenance requests.';

CREATE TABLE support_messages (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    support_ticket_id uuid NOT NULL,
    author_user_id uuid NOT NULL,
    body_ciphertext text NOT NULL,
    attachment_document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE support_messages IS 'Support conversation with explicitly identified author.';

CREATE TABLE support_access_sessions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    support_ticket_id uuid NOT NULL,
    platform_admin_id uuid NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    scope jsonb NOT NULL,
    reason text NOT NULL,
    starts_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (expires_at > starts_at)
);

COMMENT ON TABLE support_access_sessions IS 'Approved, scoped, expiring support access; never an unlogged global bypass.';

CREATE TABLE platform_role_permissions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    platform_role_id uuid NOT NULL,
    permission_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (platform_role_id, permission_id)
);

COMMENT ON TABLE platform_role_permissions IS 'Internal platform capabilities, separate from workspace role assignment.';

CREATE TABLE organizations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('individual_landlord','company','agency')),
    country_code char(2) NOT NULL,
    default_currency_code char(3) NOT NULL,
    timezone text NOT NULL,
    status text NOT NULL DEFAULT 'onboarding' CHECK (status IN ('onboarding','active','restricted','suspended','archived')),
    owner_user_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE organizations IS 'Landlord or agency workspace; billing state does not determine tenant behavior.';

CREATE TABLE organization_settings (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    allocation_order text NOT NULL DEFAULT 'oldest_due_first' CHECK (allocation_order IN ('oldest_due_first','explicit')),
    timezone text NOT NULL,
    grace_days smallint NOT NULL DEFAULT 0 CHECK (grace_days BETWEEN 0 AND 31),
    receipt_prefix varchar(20) NOT NULL,
    preferences jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_settings IS 'Typed financial defaults plus nonfinancial UI preferences.';

CREATE TABLE organization_memberships (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    status text NOT NULL DEFAULT 'invited' CHECK (status IN ('invited','active','suspended','left')),
    joined_at timestamptz,
    ended_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, user_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_memberships IS 'User access to a workspace; property grants further narrow access.';

CREATE TABLE permissions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    code text NOT NULL UNIQUE,
    description text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    domain text NOT NULL DEFAULT 'workspace' CHECK (domain IN ('workspace','platform')),
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE permissions IS 'Named permission catalog shared by role definitions.';

CREATE TABLE organization_roles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_system_template boolean NOT NULL DEFAULT false,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, code),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_roles IS 'Workspace role definitions: owner, manager, finance, caretaker and owner viewer.';

CREATE TABLE role_permissions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    organization_role_id uuid NOT NULL,
    permission_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, organization_role_id, permission_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE role_permissions IS 'Permission assignments for each workspace role.';

CREATE TABLE membership_roles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    membership_id uuid NOT NULL,
    organization_role_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    access_scope text NOT NULL DEFAULT 'assigned_properties' CHECK (access_scope IN ('all_properties','assigned_properties','owned_properties')),
    property_owner_id uuid,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    revoked_at timestamptz,
    granted_by_membership_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (expires_at IS NULL OR expires_at > starts_at),
    CHECK ((access_scope='owned_properties')=(property_owner_id IS NOT NULL))
);

COMMENT ON TABLE membership_roles IS 'Multiple workspace roles per membership.';

CREATE TABLE organization_invitations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    invited_email text,
    invited_phone text,
    organization_role_id uuid NOT NULL,
    invited_by_membership_id uuid NOT NULL,
    token_hash text NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL,
    accepted_by_user_id uuid,
    accepted_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    access_scope text NOT NULL DEFAULT 'assigned_properties' CHECK (access_scope IN ('all_properties','assigned_properties','owned_properties')),
    property_owner_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (invited_email IS NOT NULL OR invited_phone IS NOT NULL),
    CHECK ((access_scope='owned_properties')=(property_owner_id IS NOT NULL))
);

COMMENT ON TABLE organization_invitations IS 'Staff invitations with hashed, expiring, single-use tokens.';

CREATE TABLE organization_status_history (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    from_status text,
    to_status text NOT NULL,
    reason text NOT NULL,
    changed_by_user_id uuid NOT NULL,
    changed_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_status_history IS 'Append-only workspace status changes and reason.';

CREATE TABLE organization_deletion_requests (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    requested_by_membership_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('requested','reviewing','blocked','approved','completed','cancelled')),
    financial_hold_reason text,
    retention_until date,
    reviewed_by_admin_id uuid,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_deletion_requests IS 'Reviewable account closure; financial/legal holds prevent indiscriminate deletion.';

CREATE TABLE organization_invitation_properties (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    organization_invitation_id uuid NOT NULL,
    property_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, organization_invitation_id, property_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_invitation_properties IS 'Pending staff invitation property scope copied only after authenticated, single-use acceptance.';

CREATE TABLE verification_applications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    applicant_user_id uuid NOT NULL,
    kind text NOT NULL CHECK (kind IN ('applicant_identity','property_authority')),
    property_id uuid,
    management_agreement_id uuid,
    country_code char(2) NOT NULL,
    applicant_capacity text NOT NULL CHECK (applicant_capacity IN ('individual_owner','company_representative','authorized_manager')),
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','submitted','under_review','needs_information','approved','rejected','withdrawn','expired','revoked')),
    current_revision_id uuid,
    submitted_at timestamptz,
    assigned_reviewer_admin_id uuid,
    last_reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK ((kind='property_authority')=(property_id IS NOT NULL)),
    CHECK (applicant_capacity <> 'authorized_manager' OR kind <> 'property_authority' OR management_agreement_id IS NOT NULL)
);

COMMENT ON TABLE verification_applications IS 'Draft applicant case. Identity approval and property authority are separate applications; no automatic portfolio approval.';

CREATE TABLE verification_evidence_revisions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    submitted_by_user_id uuid NOT NULL,
    submitted_at timestamptz NOT NULL,
    payload_digest char(64) NOT NULL,
    applicant_snapshot jsonb NOT NULL,
    property_reference_ciphertext text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, verification_application_id, version),
    UNIQUE (organization_id, verification_application_id, id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_evidence_revisions IS 'Immutable submitted evidence version. New information creates a new revision; source documents are never replaced.';

CREATE TABLE verification_evidence_documents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    document_id uuid NOT NULL,
    evidence_kind text NOT NULL CHECK (evidence_kind IN ('identity','company_representation','ownership','management_mandate','independent_search','other')),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, revision_id, document_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_evidence_documents IS 'Private document links bound to an immutable evidence revision and declared evidence purpose.';

CREATE TABLE verification_checks (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    check_type text NOT NULL CHECK (check_type IN ('identity','company_representation','property_ownership','management_authority')),
    result text NOT NULL CHECK (result IN ('passed','failed','inconclusive')),
    method text NOT NULL,
    source_reference_ciphertext text,
    evidence_document_id uuid,
    performed_by_admin_id uuid NOT NULL,
    performed_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_checks IS 'Independent reviewer checks with provenance. Uploaded deeds alone do not establish authority.';

CREATE TABLE verification_decisions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid NOT NULL,
    reviewer_admin_id uuid NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('approved','needs_information','rejected','revoked','expired')),
    reason text NOT NULL CHECK (length(btrim(reason)) > 0),
    decided_at timestamptz NOT NULL,
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (outcome <> 'approved' OR (expires_at IS NOT NULL AND expires_at > decided_at))
);

COMMENT ON TABLE verification_decisions IS 'Immutable, reasoned decisions for one revision. Approval expiry and later revocation are explicit.';

CREATE TABLE verification_application_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    verification_application_id uuid NOT NULL,
    revision_id uuid,
    from_status text,
    to_status text NOT NULL,
    actor_user_id uuid NOT NULL,
    reason text NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verification_application_events IS 'Append-only application state transitions, actors and evidence versions, inserted by database transition guard.';

CREATE TABLE plans (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    code text NOT NULL UNIQUE,
    name text NOT NULL,
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE plans IS 'Versioned public package identity; prices and entitlements are separate.';

CREATE TABLE plan_entitlements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    plan_id uuid NOT NULL,
    feature_code text NOT NULL,
    limit_value bigint CHECK (limit_value IS NULL OR limit_value >= 0),
    enabled boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (plan_id, feature_code)
);

COMMENT ON TABLE plan_entitlements IS 'Named capabilities and unit/staff limits; NULL means unlimited.';

CREATE TABLE plan_prices (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    currency_code char(3) NOT NULL,
    plan_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    billing_interval text NOT NULL CHECK (billing_interval IN ('month','year')),
    amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
    valid_from timestamptz NOT NULL,
    valid_until timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id, currency_code),
    CHECK (valid_until IS NULL OR valid_until > valid_from)
);

COMMENT ON TABLE plan_prices IS 'Effective-dated plan prices in each market and currency.';

CREATE TABLE organization_subscriptions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    plan_price_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('trialing','active','past_due','restricted','suspended','cancelled','archived')),
    trial_ends_at timestamptz,
    current_period_start timestamptz NOT NULL,
    current_period_end timestamptz NOT NULL,
    grace_ends_at timestamptz,
    cancel_at_period_end boolean NOT NULL DEFAULT false,
    ended_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (current_period_end > current_period_start)
);

COMMENT ON TABLE organization_subscriptions IS 'Workspace SaaS lifecycle; only one current subscription per workspace.';

CREATE TABLE subscription_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    subscription_id uuid NOT NULL,
    event_type text NOT NULL,
    previous_plan_price_id uuid,
    new_plan_price_id uuid,
    occurred_at timestamptz NOT NULL,
    reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE subscription_events IS 'Immutable SaaS state and package change history.';

CREATE TABLE subscription_usage (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    subscription_id uuid NOT NULL,
    metric_code text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    quantity bigint NOT NULL CHECK (quantity >= 0),
    measured_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, subscription_id, metric_code, period_start),
    UNIQUE (organization_id, id),
    CHECK (period_end > period_start)
);

COMMENT ON TABLE subscription_usage IS 'Usage per subscription metric and period; not an unaudited cached unit count.';

CREATE TABLE subscription_invoices (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    subscription_id uuid NOT NULL,
    invoice_number text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    due_at timestamptz NOT NULL,
    status text NOT NULL CHECK (status IN ('draft','issued','void')),
    issued_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, invoice_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE subscription_invoices IS 'SaaS invoices belonging to RentWealth, not landlord rent invoices.';

CREATE TABLE subscription_invoice_lines (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    subscription_invoice_id uuid NOT NULL,
    description text NOT NULL,
    line_kind text NOT NULL CHECK (line_kind IN ('plan','proration','addon','tax','discount')),
    amount_minor bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK ((line_kind = 'discount' AND amount_minor <= 0) OR (line_kind <> 'discount' AND amount_minor >= 0))
);

COMMENT ON TABLE subscription_invoice_lines IS 'Immutable issued-price snapshots, including prorations and discounts.';

CREATE TABLE subscription_payments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    subscription_invoice_id uuid NOT NULL,
    provider_id uuid NOT NULL,
    platform_merchant_key text NOT NULL,
    provider_reference text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    status text NOT NULL CHECK (status IN ('pending','confirmed','failed','reversed')),
    confirmed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_id, platform_merchant_key, provider_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE subscription_payments IS 'Provider-confirmed payments to RentWealth merchant account; no rent payment FK.';

CREATE TABLE property_owners (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    display_name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('person','company')),
    contact_document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE property_owners IS 'Actual owners represented by an agency; portal membership can be read-only.';

CREATE TABLE properties (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    name text NOT NULL,
    country_code char(2) NOT NULL,
    timezone text NOT NULL,
    address jsonb NOT NULL,
    management_started_on date NOT NULL,
    management_ended_on date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE properties IS 'A property keeps its country, local currency and timezone.';

CREATE TABLE property_ownerships (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    property_owner_id uuid NOT NULL,
    share_basis_points integer NOT NULL CHECK (share_basis_points BETWEEN 1 AND 10000),
    starts_on date NOT NULL,
    ends_on date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE property_ownerships IS 'Effective-dated ownership shares; total may not exceed 100%.';

CREATE TABLE property_access_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    granted_by_membership_id uuid NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    membership_role_id uuid NOT NULL,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, property_id, membership_role_id),
    CHECK (expires_at IS NULL OR expires_at > starts_at)
);

COMMENT ON TABLE property_access_grants IS 'Membership access narrowed to named properties and capability.';

CREATE TABLE unit_types (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    bedrooms smallint CHECK (bedrooms IS NULL OR bedrooms >= 0),
    bathrooms numeric(4,1) CHECK (bathrooms IS NULL OR bathrooms >= 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, code),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE unit_types IS 'Configurable studios, 1BR, 2BR, commercial and other setups.';

CREATE TABLE units (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    property_id uuid NOT NULL,
    unit_type_id uuid NOT NULL,
    unit_number text NOT NULL,
    physical_status text NOT NULL DEFAULT 'ready' CHECK (physical_status IN ('ready','maintenance','retired')),
    floor_label text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, property_id, unit_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE units IS 'Physical inventory; occupancy derives from dated assignments and reservations.';

CREATE TABLE unit_rates (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    unit_id uuid NOT NULL,
    rent_minor bigint NOT NULL CHECK (rent_minor > 0),
    deposit_required_minor bigint NOT NULL CHECK (deposit_required_minor >= 0),
    valid_from date NOT NULL,
    valid_until date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (valid_until IS NULL OR valid_until > valid_from)
);

COMMENT ON TABLE unit_rates IS 'Effective-dated advertised rent; accepted lease terms remain immutable snapshots.';

CREATE TABLE property_payout_routes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    property_id uuid NOT NULL,
    property_owner_id uuid,
    payout_account_id uuid NOT NULL,
    share_basis_points integer NOT NULL CHECK (share_basis_points BETWEEN 1 AND 10000),
    starts_on date NOT NULL,
    ends_on date,
    approved_by_membership_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE property_payout_routes IS 'Approved owner/payout routing for an agency property; source funds are not pooled across unrelated owners.';

CREATE TABLE property_owner_memberships (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_owner_id uuid NOT NULL,
    membership_id uuid NOT NULL,
    starts_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz,
    revoked_at timestamptz,
    verified_by_membership_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, property_owner_id, membership_id),
    UNIQUE (organization_id, id),
    CHECK (expires_at IS NULL OR expires_at > starts_at)
);

COMMENT ON TABLE property_owner_memberships IS 'Verified owner representatives within an agency workspace; ownership alone is not login permission.';

CREATE TABLE management_agreements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    property_owner_id uuid NOT NULL,
    agreement_reference text NOT NULL,
    mandate_document_id uuid NOT NULL,
    starts_on date NOT NULL,
    ends_on date,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','submitted','active','expired','revoked','ended')),
    verified_by_admin_id uuid,
    verified_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, agreement_reference),
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE management_agreements IS 'Owner authorisation to manage a particular property, with effective dates and authority evidence.';

CREATE TABLE management_agreement_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    management_agreement_id uuid NOT NULL,
    event_type text NOT NULL,
    actor_user_id uuid NOT NULL,
    reason text NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE management_agreement_events IS 'Immutable authority and expiry/revocation history; no rewrites of historic owner statements.';

CREATE TABLE tenant_profiles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_identity_id uuid NOT NULL,
    customer_number text NOT NULL,
    display_name text NOT NULL,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('invited','active','inactive','blocked')),
    identity_link_verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, tenant_identity_id),
    UNIQUE (organization_id, customer_number),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE tenant_profiles IS 'Landlord-local customer record linked to a portable tenant with verified onboarding.';

CREATE TABLE leases (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_number text NOT NULL,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','offered','accepted','active','ended','cancelled')),
    starts_on date NOT NULL,
    ends_on date,
    previous_lease_id uuid,
    accepted_document_id uuid,
    activated_at timestamptz,
    ended_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    property_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, lease_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (ends_on IS NULL OR ends_on > starts_on),
    CHECK (previous_lease_id IS NULL OR previous_lease_id <> id)
);

COMMENT ON TABLE leases IS 'Contract identity. Renewal creates a new term; transfer can create a linked replacement lease.';

CREATE TABLE lease_parties (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    party_role text NOT NULL CHECK (party_role IN ('primary_tenant','co_tenant','guarantor')),
    rent_share_basis_points integer NOT NULL CHECK (rent_share_basis_points BETWEEN 0 AND 10000),
    starts_on date NOT NULL,
    ends_on date,
    accepted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on > starts_on),
    CHECK (party_role <> 'guarantor' OR rent_share_basis_points = 0)
);

COMMENT ON TABLE lease_parties IS 'Tenant, co-tenant or guarantor; explicit shares prevent duplicate full-rent scoring.';

CREATE TABLE lease_terms (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_id uuid NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    valid_from date NOT NULL,
    valid_until date,
    monthly_rent_minor bigint NOT NULL CHECK (monthly_rent_minor > 0),
    deposit_required_minor bigint NOT NULL CHECK (deposit_required_minor >= 0),
    due_day smallint NOT NULL CHECK (due_day BETWEEN 1 AND 31),
    grace_days smallint NOT NULL DEFAULT 0 CHECK (grace_days BETWEEN 0 AND 31),
    payment_mode text NOT NULL CHECK (payment_mode IN ('flexible_portions','agreed_installments')),
    proration_basis text NOT NULL CHECK (proration_basis IN ('actual_calendar_days','thirty_day','none')),
    accepted_at timestamptz,
    accepted_by_user_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, lease_id, version),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (valid_until IS NULL OR valid_until > valid_from)
);

COMMENT ON TABLE lease_terms IS 'Accepted, effective-dated financial snapshots; rent changes never rewrite past deadlines.';

CREATE TABLE unit_assignments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_id uuid NOT NULL,
    unit_id uuid NOT NULL,
    status text NOT NULL CHECK (status IN ('reserved','active','ended','cancelled')),
    starts_on date NOT NULL,
    ends_on date,
    reservation_expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (ends_on IS NULL OR ends_on > starts_on)
);

COMMENT ON TABLE unit_assignments IS 'Half-open occupancy [start,end); database prevents overlapping reservations/occupancy.';

CREATE TABLE lease_invitations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    token_hash text NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL,
    accepted_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE lease_invitations IS 'Tenant lease invitation, independent of staff invitations.';

CREATE TABLE installment_plans (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_term_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    status text NOT NULL CHECK (status IN ('proposed','accepted','superseded','cancelled')),
    accepted_by_user_id uuid,
    accepted_at timestamptz,
    approved_by_membership_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (period_end > period_start)
);

COMMENT ON TABLE installment_plans IS 'Approved dates and amounts for a tenant share; approvals must precede affected deadlines.';

CREATE TABLE installment_milestones (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    installment_plan_id uuid NOT NULL,
    sequence smallint NOT NULL CHECK (sequence > 0),
    due_at timestamptz NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    grace_ends_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, installment_plan_id, sequence),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (grace_ends_at >= due_at)
);

COMMENT ON TABLE installment_milestones IS 'Milestones sum to the accepted tenant rent share for that period.';

CREATE TABLE unit_transfers (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    tenant_profile_id uuid NOT NULL,
    old_assignment_id uuid NOT NULL,
    new_assignment_id uuid,
    target_unit_id uuid NOT NULL,
    effective_on date NOT NULL,
    status text NOT NULL CHECK (status IN ('requested','quoted','accepted','reserved','ready','completed','cancelled','expired')),
    approved_by_membership_id uuid,
    accepted_by_user_id uuid,
    accepted_quote_id uuid,
    reservation_expires_at timestamptz,
    completed_at timestamptz,
    idempotency_key text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, idempotency_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (new_assignment_id IS NULL OR new_assignment_id <> old_assignment_id)
);

COMMENT ON TABLE unit_transfers IS 'Approved same-workspace, same-currency unit upgrade/downgrade; current lease survives failure.';

CREATE TABLE transfer_quotes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    unit_transfer_id uuid NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    old_term_id uuid NOT NULL,
    new_term_id uuid,
    proration_basis text NOT NULL CHECK (proration_basis IN ('actual_calendar_days','thirty_day','none')),
    expires_at timestamptz NOT NULL,
    accepted_at timestamptz,
    superseded_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, unit_transfer_id, version),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE transfer_quotes IS 'Versioned transfer proposal; sums are line items, not silently overwritten balance columns.';

CREATE TABLE transfer_quote_lines (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    transfer_quote_id uuid NOT NULL,
    line_kind text NOT NULL CHECK (line_kind IN ('old_rent','new_rent','prepaid_credit','deposit_transfer','deposit_topup','refund','deduction')),
    description text NOT NULL,
    period_start date,
    period_end date,
    signed_amount_minor bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE transfer_quote_lines IS 'Explicit old/new rent, credit, deposit top-up, refund and deduction calculations.';

CREATE TABLE lease_closeouts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    lease_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    unit_transfer_id uuid,
    inspection_document_id uuid,
    status text NOT NULL CHECK (status IN ('draft','disputed','agreed','completed')),
    handover_on date NOT NULL,
    approved_by_membership_id uuid,
    tenant_accepted_at timestamptz,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE lease_closeouts IS 'Final statement, inspection and debt retention; end of lease does not mean debt deletion.';

CREATE TABLE billing_runs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    run_key text NOT NULL,
    status text NOT NULL CHECK (status IN ('queued','running','completed','failed')),
    started_at timestamptz,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, run_key),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE billing_runs IS 'Idempotent periodic billing execution; retries never create duplicate rent.';

CREATE TABLE invoices (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    tenant_profile_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    lease_term_id uuid NOT NULL,
    billing_run_id uuid,
    invoice_number text NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','issued','void')),
    issued_at timestamptz,
    billing_key text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, invoice_number),
    UNIQUE (organization_id, billing_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (period_end > period_start)
);

COMMENT ON TABLE invoices IS 'Tenant share invoice; balances are derived from charges, corrections and verified allocations.';

CREATE TABLE invoice_lines (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    invoice_id uuid NOT NULL,
    line_number smallint NOT NULL CHECK (line_number > 0),
    charge_kind text NOT NULL CHECK (charge_kind IN ('rent','utility','deposit','late_fee','service_fee','other')),
    description text NOT NULL,
    subtotal_minor bigint NOT NULL CHECK (subtotal_minor >= 0),
    tax_minor bigint NOT NULL DEFAULT 0 CHECK (tax_minor >= 0),
    period_start date,
    period_end date,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, invoice_id, line_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE invoice_lines IS 'Rent, utility, deposit and fees stay distinct; only eligible rent enters the score.';

CREATE TABLE payment_obligations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    invoice_line_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    installment_milestone_id uuid,
    due_at timestamptz NOT NULL,
    grace_ends_at timestamptz NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    credit_eligible boolean NOT NULL DEFAULT false,
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','void')),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (grace_ends_at >= due_at)
);

COMMENT ON TABLE payment_obligations IS 'Scorable amount due per milestone and debtor; unpaid portions age even with no payment.';

CREATE TABLE credit_notes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    invoice_id uuid NOT NULL,
    note_number text NOT NULL,
    reason text NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    issued_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, note_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE credit_notes IS 'Approved credit corrections; never edit issued original charge/payment history.';

CREATE TABLE obligation_adjustments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_obligation_id uuid NOT NULL,
    credit_note_id uuid,
    signed_amount_minor bigint NOT NULL CHECK (signed_amount_minor <> 0),
    reason text NOT NULL,
    effective_at timestamptz NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE obligation_adjustments IS 'Signed append-only correction, with valid and recorded dates for reproducible scoring.';

CREATE TABLE provider_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    provider_id uuid NOT NULL,
    provider_account_reference text NOT NULL,
    country_code char(2) NOT NULL,
    credentials_secret_ref text NOT NULL,
    webhook_secret_ref text NOT NULL,
    status text NOT NULL CHECK (status IN ('pending','verified','suspended','closed')),
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_id, provider_account_reference),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE provider_accounts IS 'Landlord collection adapter; secret-manager references only.';

CREATE TABLE payout_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    destination_type text NOT NULL CHECK (destination_type IN ('bank','mobile_money')),
    account_token_ciphertext text NOT NULL,
    display_last_four varchar(4),
    status text NOT NULL CHECK (status IN ('pending','verified','suspended','closed')),
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE payout_accounts IS 'Verified destination; account/token details are encrypted, not raw bank credentials.';

CREATE TABLE collection_references (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    reference text NOT NULL,
    channel text NOT NULL,
    active_from timestamptz NOT NULL,
    retired_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE collection_references IS 'Permanent reference per lease assignment and tenant; never reassign old references.';

CREATE TABLE payment_intents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    invoice_id uuid,
    collection_reference_id uuid,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    idempotency_key text NOT NULL,
    provider_reference text,
    channel text NOT NULL,
    status text NOT NULL CHECK (status IN ('initiated','pending','confirmed','failed','expired')),
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    property_id uuid NOT NULL,
    market_payment_capability_id uuid NOT NULL,
    payout_route_id uuid NOT NULL,
    retry_of_intent_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, idempotency_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (retry_of_intent_id IS NULL OR retry_of_intent_id <> id)
);

COMMENT ON TABLE payment_intents IS 'Idempotent initiated collection; not evidence that money arrived.';

CREATE TABLE provider_webhook_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    provider_account_id uuid NOT NULL,
    provider_event_key text NOT NULL,
    event_type text NOT NULL,
    provider_reference text,
    payload_sha256 char(64) NOT NULL,
    payload_document_id uuid,
    signature_verified_at timestamptz,
    received_at timestamptz NOT NULL,
    processed_at timestamptz,
    processing_status text NOT NULL CHECK (processing_status IN ('received','verified','processed','rejected','failed')),
    last_error_code text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, provider_event_key),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE provider_webhook_events IS 'Verified provider inbox with duplicate guard and immutable evidence hash.';

CREATE TABLE payments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    property_id uuid,
    payment_intent_id uuid,
    collection_reference_id uuid,
    tenant_profile_id uuid,
    provider_reference text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    status text NOT NULL CHECK (status IN ('pending','confirmed','failed')),
    funding_source text NOT NULL CHECK (funding_source IN ('tenant','family','employer','lender','unknown')),
    provider_paid_at timestamptz,
    verified_at timestamptz,
    confirmation_event_id uuid,
    matched_by_membership_id uuid,
    match_reason text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, provider_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (status <> 'confirmed' OR (provider_paid_at IS NOT NULL AND verified_at IS NOT NULL))
);

COMMENT ON TABLE payments IS 'Observed cash movement; unmatched third-party payments may have no tenant until verified matching.';

CREATE TABLE payment_matching_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    payment_id uuid NOT NULL,
    from_property_id uuid,
    to_property_id uuid NOT NULL,
    from_tenant_profile_id uuid,
    to_tenant_profile_id uuid NOT NULL,
    actor_membership_id uuid NOT NULL,
    evidence_document_id uuid,
    reason text NOT NULL,
    matched_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE payment_matching_events IS 'Immutable matching/reassignment audit for bad references and family/employer payers.';

CREATE TABLE payment_allocations (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid NOT NULL,
    payment_obligation_id uuid NOT NULL,
    unit_transfer_id uuid,
    entry_type text NOT NULL CHECK (entry_type IN ('apply','release')),
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    reverses_allocation_id uuid,
    allocation_key text NOT NULL,
    effective_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, allocation_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK ((entry_type = 'apply' AND reverses_allocation_id IS NULL) OR (entry_type = 'release' AND reverses_allocation_id IS NOT NULL))
);

COMMENT ON TABLE payment_allocations IS 'Append-only apply/release entries; no payment or obligation can be overallocated.';

CREATE TABLE payment_reversals (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid NOT NULL,
    provider_event_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    reason text NOT NULL,
    effective_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, provider_event_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE payment_reversals IS 'Confirmed reversal/chargeback; release affected allocations in the same transaction.';

CREATE TABLE receipts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    receipt_number text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    issued_at timestamptz NOT NULL,
    artifact_document_id uuid,
    supersedes_receipt_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, receipt_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE receipts IS 'Immutable confirmed-payment receipts; correction references supersede rather than overwrite.';

CREATE TABLE settlements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    provider_account_id uuid NOT NULL,
    payout_account_id uuid NOT NULL,
    provider_settlement_reference text NOT NULL,
    gross_minor bigint NOT NULL,
    fees_minor bigint NOT NULL,
    net_minor bigint NOT NULL,
    status text NOT NULL CHECK (status IN ('pending','paid','failed','reconciling','reconciled')),
    paid_at timestamptz,
    reconciled_by_membership_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (provider_account_id, provider_settlement_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (gross_minor = fees_minor + net_minor)
);

COMMENT ON TABLE settlements IS 'Provider payout batch; does not determine the tenant paid date.';

CREATE TABLE settlement_items (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    settlement_id uuid NOT NULL,
    payment_id uuid NOT NULL,
    provider_item_reference text NOT NULL,
    payment_reversal_id uuid,
    item_kind text NOT NULL CHECK (item_kind IN ('collection','reversal','adjustment')),
    gross_minor bigint NOT NULL,
    fee_minor bigint NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, settlement_id, provider_item_reference),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE settlement_items IS 'Maps each collection or reversal to payout evidence and disclosed fees.';

CREATE TABLE payout_account_verifications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    payout_account_id uuid NOT NULL,
    reviewed_by_admin_id uuid NOT NULL,
    beneficiary_digest char(64) NOT NULL,
    provider_reference text NOT NULL,
    status text NOT NULL CHECK (status IN ('verified','rejected','revoked')),
    verified_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (expires_at > verified_at)
);

COMMENT ON TABLE payout_account_verifications IS 'Independent payout-beneficiary checks; a change creates a new account/version requiring re-verification.';

CREATE TABLE collection_blocks (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    property_id uuid NOT NULL,
    reason_code text NOT NULL CHECK (reason_code IN ('verification_pending','verification_revoked','merchant_restricted','payout_changed','provider_outage','platform_error')),
    reason text NOT NULL,
    starts_at timestamptz NOT NULL,
    ends_at timestamptz,
    recorded_by_user_id uuid NOT NULL,
    source_verification_application_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (ends_at IS NULL OR ends_at > starts_at)
);

COMMENT ON TABLE collection_blocks IS 'Administrative/provider collection pauses. Preserve receipts and prevent tenant score penalties in overlapping periods.';

CREATE TABLE payment_intent_targets (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_intent_id uuid NOT NULL,
    payment_obligation_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, payment_intent_id, payment_obligation_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE payment_intent_targets IS 'Exact requested portion targets; intentions are not cash and never reduce balances before verified allocation.';

CREATE TABLE ledger_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    account_code text NOT NULL,
    account_name text NOT NULL,
    account_class text NOT NULL CHECK (account_class IN ('asset','liability','equity','income','expense')),
    tenant_profile_id uuid,
    lease_id uuid,
    active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, currency_code, account_code),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE ledger_accounts IS 'Per-workspace, per-currency chart of accounts; no cross-currency balancing.';

CREATE TABLE journal_entries (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    business_key text NOT NULL,
    entry_kind text NOT NULL CHECK (entry_kind IN ('charge','collection','allocation','settlement','fee','refund','reversal','deposit','transfer','opening','correction')),
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','posted')),
    effective_at timestamptz NOT NULL,
    posted_at timestamptz,
    payment_id uuid,
    invoice_id uuid,
    settlement_id uuid,
    refund_id uuid,
    unit_transfer_id uuid,
    reverses_journal_entry_id uuid,
    description text NOT NULL,
    created_by_membership_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, business_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (status <> 'posted' OR posted_at IS NOT NULL),
    CHECK (num_nonnulls(payment_id, invoice_id, settlement_id, refund_id, unit_transfer_id) <= 1)
);

COMMENT ON TABLE journal_entries IS 'Posted balanced journal headers are immutable; corrections post linked reversals.';

CREATE TABLE journal_postings (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    journal_entry_id uuid NOT NULL,
    ledger_account_id uuid NOT NULL,
    side text NOT NULL CHECK (side IN ('debit','credit')),
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    line_number integer NOT NULL CHECK (line_number > 0),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, journal_entry_id, line_number),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE journal_postings IS 'Positive debit or credit lines; deferred constraint enforces balanced posted journals.';

CREATE TABLE deposit_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    tenant_profile_id uuid NOT NULL,
    lease_id uuid NOT NULL,
    ledger_account_id uuid NOT NULL UNIQUE,
    required_minor bigint NOT NULL CHECK (required_minor >= 0),
    status text NOT NULL CHECK (status IN ('open','closing','closed')),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, tenant_profile_id, lease_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE deposit_accounts IS 'Lease-specific deposit liability, separate from rent and credit score inputs.';

CREATE TABLE refunds (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    payment_id uuid,
    deposit_account_id uuid,
    provider_account_id uuid NOT NULL,
    provider_refund_reference text,
    idempotency_key text NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    status text NOT NULL CHECK (status IN ('requested','approved','processing','succeeded','failed','cancelled')),
    reason text NOT NULL,
    approved_by_membership_id uuid,
    confirmed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, idempotency_key),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (num_nonnulls(payment_id, deposit_account_id) = 1),
    CHECK (status <> 'succeeded' OR confirmed_at IS NOT NULL)
);

COMMENT ON TABLE refunds IS 'Overpayment refund or deposit return; a deposit return does not undo paid-rent history.';

CREATE TABLE deposit_movements (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    deposit_account_id uuid NOT NULL,
    movement_kind text NOT NULL CHECK (movement_kind IN ('funding','topup','deduction','refund','transfer_in','transfer_out','correction')),
    signed_amount_minor bigint NOT NULL CHECK (signed_amount_minor <> 0),
    source_allocation_id uuid UNIQUE,
    refund_id uuid,
    unit_transfer_id uuid,
    journal_entry_id uuid NOT NULL,
    effective_at timestamptz NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE deposit_movements IS 'Append-only deposit funding, agreed deductions, returns and paired same-owner transfers.';

CREATE TABLE tenant_verifications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    verification_type text NOT NULL,
    evidence_document_id uuid NOT NULL,
    provider_reference text,
    status text NOT NULL CHECK (status IN ('pending','verified','rejected','expired')),
    reviewed_by_admin_id uuid,
    verified_at timestamptz,
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE tenant_verifications IS 'Private country-specific identity verification and expiry; no raw national ID fields.';

CREATE TABLE score_policy_versions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    policy_code text NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    country_code char(2) NOT NULL,
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','published','retired')),
    baseline_score integer NOT NULL DEFAULT 500,
    floor_score integer NOT NULL DEFAULT 300,
    ceiling_score integer NOT NULL DEFAULT 850,
    minimum_verified_months smallint NOT NULL DEFAULT 6 CHECK (minimum_verified_months >= 0),
    inactive_after_days integer NOT NULL DEFAULT 60 CHECK (inactive_after_days > 0),
    decay_interval_days integer CHECK (decay_interval_days IS NULL OR decay_interval_days > 0),
    decay_step_points integer CHECK (decay_step_points IS NULL OR decay_step_points > 0),
    decay_direction text NOT NULL DEFAULT 'above_baseline_only' CHECK (decay_direction IN ('above_baseline_only','toward_baseline')),
    lender_funded_positive_points boolean NOT NULL DEFAULT false,
    effective_from timestamptz,
    published_at timestamptz,
    approved_by_admin_id uuid,
    algorithm_hash char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (policy_code, version),
    CHECK (floor_score <= baseline_score AND baseline_score <= ceiling_score),
    CHECK (status <> 'published' OR (published_at IS NOT NULL AND effective_from IS NOT NULL AND approved_by_admin_id IS NOT NULL))
);

COMMENT ON TABLE score_policy_versions IS 'Immutable once published; deck point model is a draft, not a bank/FICO model.';

CREATE TABLE score_rules (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    score_policy_version_id uuid NOT NULL,
    rule_code text NOT NULL CHECK (rule_code IN ('full_on_time','plan_met','within_grace','late','arrears_carried','funded_no_reward','inactivity')),
    priority integer NOT NULL CHECK (priority > 0),
    points_delta integer NOT NULL,
    description text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (score_policy_version_id, rule_code),
    UNIQUE (score_policy_version_id, priority)
);

COMMENT ON TABLE score_rules IS 'One winning outcome per tenant month; all portions on time count as on-time rent.';

CREATE TABLE credit_market_rules (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    currency_code char(3) NOT NULL,
    score_policy_version_id uuid NOT NULL,
    minimum_monthly_rent_minor bigint NOT NULL CHECK (minimum_monthly_rent_minor >= 0),
    grace_tier_days smallint NOT NULL CHECK (grace_tier_days BETWEEN 0 AND 31),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (score_policy_version_id, currency_code),
    UNIQUE (id, currency_code)
);

COMMENT ON TABLE credit_market_rules IS 'Minimum realistic rent and grace policy in local currency; never compare nominal KES with GBP.';

CREATE TABLE credit_accounts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL UNIQUE,
    home_country_code char(2) NOT NULL,
    current_snapshot_id uuid,
    status text NOT NULL DEFAULT 'building' CHECK (status IN ('building','active','review','inactive','closed')),
    last_verified_activity_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_accounts IS 'Permanent portable score account. Current snapshot is a pointer to evidence, not an editable points total.';

CREATE TABLE credit_cycles (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    score_policy_version_id uuid NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    revision integer NOT NULL CHECK (revision > 0),
    status text NOT NULL CHECK (status IN ('provisional','final','excluded')),
    facts_as_of timestamptz NOT NULL,
    verified_month boolean NOT NULL DEFAULT false,
    supersedes_cycle_id uuid,
    superseded_at timestamptz,
    finalized_at timestamptz,
    outcome_rule_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    exclusion_reason text,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (credit_account_id, period_start, revision),
    CHECK (period_start = date_trunc('month',period_start)::date),
    CHECK (period_end = (period_start + INTERVAL '1 month')::date),
    CHECK (supersedes_cycle_id IS NULL OR supersedes_cycle_id <> id),
    CHECK (status <> 'excluded' OR (exclusion_reason IS NOT NULL AND NOT verified_month AND outcome_rule_id IS NULL))
);

COMMENT ON TABLE credit_cycles IS 'One canonical monthly assessment per tenant, across multiple leases; source corrections create a revision.';

CREATE TABLE credit_cycle_inputs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    credit_cycle_id uuid NOT NULL,
    payment_obligation_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    amount_due_minor bigint NOT NULL CHECK (amount_due_minor >= 0),
    paid_on_time_minor bigint NOT NULL CHECK (paid_on_time_minor >= 0),
    paid_in_grace_minor bigint NOT NULL CHECK (paid_in_grace_minor >= 0),
    paid_late_minor bigint NOT NULL CHECK (paid_late_minor >= 0),
    unpaid_minor bigint NOT NULL CHECK (unpaid_minor >= 0),
    lender_funded_minor bigint NOT NULL DEFAULT 0 CHECK (lender_funded_minor >= 0),
    days_late integer NOT NULL CHECK (days_late >= 0),
    landlord_verified boolean NOT NULL,
    property_verified boolean NOT NULL,
    tenant_verified boolean NOT NULL,
    payment_mode text NOT NULL CHECK (payment_mode IN ('flexible_portions','agreed_installments')),
    all_milestones_met boolean NOT NULL,
    arrears_carried boolean NOT NULL,
    source_digest char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, credit_cycle_id, payment_obligation_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code),
    CHECK (amount_due_minor = paid_on_time_minor + paid_in_grace_minor + paid_late_minor + unpaid_minor),
    CHECK (lender_funded_minor <= paid_on_time_minor + paid_in_grace_minor + paid_late_minor)
);

COMMENT ON TABLE credit_cycle_inputs IS 'Immutable source facts per rent obligation, with verification snapshots and money provenance.';

CREATE TABLE credit_input_payments (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    currency_code char(3) NOT NULL,
    credit_cycle_input_id uuid NOT NULL,
    payment_allocation_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor > 0),
    effective_paid_at timestamptz NOT NULL,
    funding_source text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, credit_cycle_input_id, payment_allocation_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, id, currency_code)
);

COMMENT ON TABLE credit_input_payments IS 'Links point-in-time rent evidence to exact verified payment allocations.';

CREATE TABLE credit_recalculation_runs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    score_policy_version_id uuid NOT NULL,
    reason text NOT NULL,
    trigger_dispute_id uuid,
    status text NOT NULL CHECK (status IN ('pending','running','completed','failed')),
    source_cutoff_at timestamptz NOT NULL,
    algorithm_hash char(64) NOT NULL,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_recalculation_runs IS 'New deterministic event stream after corrections; old streams/reports remain auditable.';

CREATE TABLE credit_score_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    recalculation_run_id uuid NOT NULL,
    credit_cycle_id uuid,
    score_rule_id uuid NOT NULL,
    sequence integer NOT NULL CHECK (sequence > 0),
    event_kind text NOT NULL CHECK (event_kind IN ('cycle_result','inactivity')),
    computed_delta integer NOT NULL,
    previous_score integer NOT NULL,
    result_score integer NOT NULL,
    effective_at timestamptz NOT NULL,
    evidence_digest char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (recalculation_run_id, sequence),
    UNIQUE (recalculation_run_id, credit_cycle_id),
    CHECK ((event_kind = 'cycle_result' AND credit_cycle_id IS NOT NULL) OR (event_kind = 'inactivity' AND credit_cycle_id IS NULL))
);

COMMENT ON TABLE credit_score_events IS 'Append-only ordered point ledger; clamp every event to its policy floor/ceiling.';

CREATE TABLE score_snapshots (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    score_policy_version_id uuid NOT NULL,
    recalculation_run_id uuid NOT NULL,
    last_event_id uuid,
    score integer NOT NULL,
    verified_month_count integer NOT NULL CHECK (verified_month_count >= 0),
    has_active_arrears boolean NOT NULL,
    is_stale boolean NOT NULL,
    facts_as_of timestamptz NOT NULL,
    calculated_at timestamptz NOT NULL,
    source_digest char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE score_snapshots IS 'Immutable explainable score result tied to policy, cutoff, run and evidence digest.';

CREATE TABLE credit_disputes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    credit_cycle_id uuid,
    opened_by_user_id uuid NOT NULL,
    evidence_document_id uuid,
    reason text NOT NULL,
    status text NOT NULL CHECK (status IN ('open','investigating','resolved','rejected','withdrawn')),
    reviewed_by_admin_id uuid,
    resolution_document_id uuid,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_disputes IS 'Tenant challenge to scoring; reviewers correct evidence then replay the score stream.';

CREATE TABLE credit_risk_flags (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    source_organization_id uuid,
    flag_code text NOT NULL,
    status text NOT NULL CHECK (status IN ('open','reviewing','cleared','confirmed')),
    evidence_document_id uuid,
    raised_by_admin_id uuid,
    resolved_by_admin_id uuid,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_risk_flags IS 'Time-bounded review holds for evidence inconsistencies or collusion; not a free-form score edit.';

CREATE TABLE credit_cycle_exclusions (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    credit_cycle_id uuid NOT NULL,
    collection_block_id uuid NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, credit_cycle_id, collection_block_id),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE credit_cycle_exclusions IS 'Immutable links from a score month to administrative payment blocks; excluded months produce no reward or penalty.';

CREATE TABLE tenant_consents (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    purpose text NOT NULL CHECK (purpose IN ('report_sharing','rental_screening','credit_assessment')),
    notice_version text NOT NULL,
    data_scope jsonb NOT NULL,
    granted_by_user_id uuid NOT NULL,
    granted_at timestamptz NOT NULL,
    expires_at timestamptz,
    revoked_at timestamptz,
    evidence_document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_recipient_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (expires_at IS NULL OR expires_at > granted_at)
);

COMMENT ON TABLE tenant_consents IS 'Versioned purpose, recipient, data scope and expiry; revocation is explicit and audited.';

CREATE TABLE credit_reports (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    score_snapshot_id uuid NOT NULL,
    report_number text NOT NULL UNIQUE,
    report_digest char(64) NOT NULL,
    artifact_document_id uuid NOT NULL,
    issued_at timestamptz NOT NULL,
    valid_until timestamptz NOT NULL,
    supersedes_report_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (valid_until > issued_at)
);

COMMENT ON TABLE credit_reports IS 'Immutable report snapshot, including policy identity and corrected/superseded report linkage.';

CREATE TABLE report_share_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_report_id uuid NOT NULL,
    tenant_consent_id uuid NOT NULL,
    token_hash text NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_by_user_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_recipient_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE report_share_grants IS 'Hashed single report access token, consent-bound recipient, expiry and revocation.';

CREATE TABLE report_access_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    report_share_grant_id uuid NOT NULL,
    accessed_by_user_id uuid,
    accessed_at timestamptz NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('allowed','expired','revoked','denied')),
    request_id uuid NOT NULL,
    report_recipient_id uuid,
    ip_fingerprint_hash char(64),
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE report_access_logs IS 'Immutable disclosure audit; evidence access does not grant bulk identity/profile access.';

CREATE TABLE document_access_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    document_id uuid NOT NULL,
    grantee_user_id uuid,
    tenant_consent_id uuid,
    purpose text NOT NULL,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    report_recipient_id uuid,
    verification_application_id uuid,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (num_nonnulls(grantee_user_id,report_recipient_id)=1)
);

COMMENT ON TABLE document_access_grants IS 'Private evidence disclosure grants; a file FK alone never authorizes reading its bytes.';

CREATE TABLE report_recipients (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_identity_id uuid NOT NULL,
    display_name text NOT NULL,
    contact_ciphertext text,
    contact_hash char(64),
    verified_user_id uuid,
    verified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE report_recipients IS 'Tenant-selected external report recipients; no lender account, products or underwriting records.';

CREATE TABLE credit_review_cases (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_account_id uuid NOT NULL,
    credit_dispute_id uuid,
    credit_risk_flag_id uuid,
    purpose text NOT NULL,
    status text NOT NULL DEFAULT 'open' CHECK (status IN ('open','under_review','resolved','closed')),
    opened_by_user_id uuid NOT NULL,
    opened_at timestamptz NOT NULL,
    closed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (num_nonnulls(credit_dispute_id,credit_risk_flag_id)=1)
);

COMMENT ON TABLE credit_review_cases IS 'Purpose-limited dispute or fraud review of one tenant account. General administration is insufficient.';

CREATE TABLE credit_review_access_grants (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_review_case_id uuid NOT NULL,
    credit_account_id uuid NOT NULL,
    reviewer_admin_id uuid NOT NULL,
    approved_by_admin_id uuid NOT NULL,
    allowed_scopes text[] NOT NULL,
    purpose text NOT NULL,
    starts_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (expires_at > starts_at),
    CHECK (reviewer_admin_id <> approved_by_admin_id),
    CHECK (allowed_scopes <@ ARRAY['score_facts','rent_evidence']::text[] AND cardinality(allowed_scopes)>0)
);

COMMENT ON TABLE credit_review_access_grants IS 'Named credit reviewer, case, subject, minimal scopes, independent approval and expiry; not a super admin wildcard.';

CREATE TABLE credit_review_access_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    credit_review_access_grant_id uuid NOT NULL,
    actor_admin_id uuid NOT NULL,
    credit_account_id uuid NOT NULL,
    requested_scope text NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('allowed','denied')),
    request_id uuid NOT NULL,
    accessed_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE credit_review_access_logs IS 'Immutable allowed/denied case access audit without copying personal score values into generic logs.';

CREATE TABLE payment_disputes (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    payment_id uuid,
    payment_obligation_id uuid,
    opened_by_user_id uuid NOT NULL,
    evidence_document_id uuid,
    reason text NOT NULL,
    status text NOT NULL CHECK (status IN ('open','investigating','resolved','rejected','withdrawn')),
    reviewed_by_membership_id uuid,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    CHECK (num_nonnulls(payment_id,payment_obligation_id) >= 1)
);

COMMENT ON TABLE payment_disputes IS 'Payment/date disputes require evidence; submitting a dispute never edits paid dates.';

CREATE TABLE verified_payment_date_corrections (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    payment_id uuid NOT NULL,
    payment_dispute_id uuid NOT NULL,
    effective_paid_at timestamptz NOT NULL,
    evidence_document_id uuid NOT NULL,
    approved_by_membership_id uuid NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE verified_payment_date_corrections IS 'Append-only approved provider/bank timing evidence, replayable by credit engine.';

CREATE TABLE maintenance_requests (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_profile_id uuid NOT NULL,
    unit_assignment_id uuid NOT NULL,
    assigned_membership_id uuid,
    subject text NOT NULL,
    description text NOT NULL,
    priority text NOT NULL CHECK (priority IN ('low','normal','high','urgent')),
    status text NOT NULL CHECK (status IN ('open','assigned','in_progress','resolved','closed')),
    resolved_at timestamptz,
    tenant_confirmed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE maintenance_requests IS 'Tenant service route attached to an assignment; independent of lender participation.';

CREATE TABLE maintenance_updates (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    maintenance_request_id uuid NOT NULL,
    author_user_id uuid NOT NULL,
    message text NOT NULL,
    document_id uuid,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE maintenance_updates IS 'Service history and evidence, never changes an agreed rent deadline implicitly.';

CREATE TABLE notification_templates (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    code text NOT NULL,
    version integer NOT NULL CHECK (version > 0),
    channel text NOT NULL CHECK (channel IN ('sms','email','whatsapp','push')),
    locale text NOT NULL,
    body_template text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (code, version, channel, locale)
);

COMMENT ON TABLE notification_templates IS 'Versioned channel/language content; no hardcoded Kenyan billing date.';

CREATE TABLE notifications (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    tenant_profile_id uuid,
    recipient_user_id uuid,
    template_id uuid NOT NULL,
    payment_obligation_id uuid,
    receipt_id uuid,
    scheduled_at timestamptz NOT NULL,
    deduplication_key text NOT NULL,
    status text NOT NULL CHECK (status IN ('queued','sent','failed','cancelled')),
    redacted_variables jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, deduplication_key),
    UNIQUE (organization_id, id),
    CHECK (num_nonnulls(tenant_profile_id,recipient_user_id) >= 1)
);

COMMENT ON TABLE notifications IS 'Reminders and receipts carry deduplication keys and point to source records.';

CREATE TABLE notification_attempts (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    notification_id uuid NOT NULL,
    attempt integer NOT NULL CHECK (attempt > 0),
    provider_reference text,
    status text NOT NULL CHECK (status IN ('sent','delivered','failed')),
    error_code text,
    attempted_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, notification_id, attempt),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE notification_attempts IS 'Immutable delivery attempts/provider receipts; retries are observable.';

CREATE TABLE organization_audit_logs (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    actor_user_id uuid,
    support_access_session_id uuid,
    action text NOT NULL,
    subject_type text NOT NULL,
    subject_id uuid,
    request_id uuid NOT NULL,
    redacted_context jsonb NOT NULL DEFAULT '{}'::jsonb,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE organization_audit_logs IS 'Append-only redacted activity envelope; entity IDs may refer to archived subjects.';

CREATE TABLE outbox_events (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid,
    aggregate_type text NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type text NOT NULL,
    event_key text NOT NULL UNIQUE,
    redacted_payload jsonb NOT NULL,
    available_at timestamptz NOT NULL,
    published_at timestamptz,
    attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    last_error_code text,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE outbox_events IS 'Transactional event envelope; business mutations commit with their downstream work.';

CREATE TABLE idempotency_keys (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    organization_id uuid NOT NULL,
    actor_user_id uuid NOT NULL,
    operation text NOT NULL,
    idempotency_key text NOT NULL,
    request_sha256 char(64) NOT NULL,
    status text NOT NULL CHECK (status IN ('processing','completed','failed')),
    response_document_id uuid,
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, actor_user_id, operation, idempotency_key),
    UNIQUE (organization_id, id)
);

COMMENT ON TABLE idempotency_keys IS 'API duplicate guard is scoped by workspace, actor and endpoint.';

CREATE TABLE referrals (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    referrer_user_id uuid NOT NULL,
    referred_organization_id uuid NOT NULL UNIQUE,
    campaign_code text NOT NULL,
    status text NOT NULL CHECK (status IN ('submitted','verified','qualified','rejected')),
    qualified_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE referrals IS 'Optional caretaker/block onboarding referrals; no automatic reward entitlement.';

CREATE TABLE referral_rewards (
    id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    currency_code char(3) NOT NULL,
    referral_id uuid NOT NULL,
    amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
    approved_by_admin_id uuid,
    status text NOT NULL CHECK (status IN ('proposed','approved','paid','cancelled')),
    payment_reference text,
    paid_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (id, currency_code)
);

COMMENT ON TABLE referral_rewards IS 'Approved reward accounting separate from tenant money.';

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

COMMIT;
