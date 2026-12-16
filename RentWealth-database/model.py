"""Canonical RentWealth design. SQL, DBML, dictionary and ER diagrams use this model."""
from dataclasses import dataclass, field
from collections import OrderedDict

@dataclass
class Column:
    name: str
    sql_type: str
    required: bool = True
    pk: bool = False
    ref: str | None = None
    default: str | None = None
    check: str | None = None
    unique: bool = False
    note: str = ''
    same_currency: bool = False

@dataclass
class Table:
    name: str
    module: str
    description: str
    columns: list[Column] = field(default_factory=list)
    org: bool = False
    money: bool = False
    immutable: bool = False
    uniques: list[tuple] = field(default_factory=list)
    checks: list[str] = field(default_factory=list)
    indexes: list[tuple] = field(default_factory=list)

TABLES: OrderedDict[str, Table] = OrderedDict()
MODULES = OrderedDict([
('01_identity','Identity and market reference data'),
('02_platform','Platform administration and support'),
('03_workspaces','Landlord workspaces, permissions and verification'),
('04_saas','SaaS plans, subscriptions and platform revenue'),
('05_properties','Properties, ownership and physical units'),
('06_tenancies','Leases, installment agreements and unit transfers'),
('07_billing','Invoices, rent obligations and corrections'),
('08_payments','Cashless collections, matching and settlement'),
('09_accounting','Double-entry ledger, deposits and refunds'),
('10_credit','Portable credit history, policy versions and score events'),
('11_reports','Tenant consent, private reports and case access'),
('12_operations','Maintenance, communication and operational reliability'),
])

def table(name, module, description, spec='', *, org=False, money=False, immutable=False,
          uniques=(), checks=(), indexes=(), pk=True):
    t=Table(name,module,description,org=org,money=money,immutable=immutable,
            uniques=list(uniques),checks=list(checks),indexes=list(indexes))
    if pk:t.columns.append(Column('id','uuid',pk=True,default='gen_random_uuid()'))
    if org:t.columns.append(Column('organization_id','uuid',ref='organizations'))
    if money:t.columns.append(Column('currency_code','char(3)',ref='currencies.code'))
    for line in spec.strip().splitlines():
        if not line.strip() or line.lstrip().startswith('#'):continue
        p=[x.strip() for x in line.split('|')]
        c=Column(p[0],p[1])
        for flag in p[2:]:
            if flag=='?':c.required=False
            elif flag=='PK':c.pk=True
            elif flag=='UQ':c.unique=True
            elif flag=='CC':c.same_currency=True
            elif flag.startswith('@'):c.ref=flag[1:]
            elif flag.startswith('='):c.default=flag[1:]
            elif flag.startswith('CHECK:'):c.check=flag[6:]
            elif flag.startswith('NOTE:'):c.note=flag[5:]
            else:raise ValueError((name,line,flag))
        t.columns.append(c)
    t.columns.append(Column('created_at','timestamptz',default='CURRENT_TIMESTAMP'))
    if not immutable:t.columns.append(Column('updated_at','timestamptz',default='CURRENT_TIMESTAMP'))
    if org:t.uniques.append(('organization_id','id'))
    if money:
        t.uniques.append(('organization_id','id','currency_code') if org else ('id','currency_code'))
    assert name not in TABLES
    TABLES[name]=t
    return t

# 01. Global identity is separate from each landlord's tenant/customer record.
table('countries','01_identity','Country reference; market rules are not hard-coded to Kenya.', '''
code|char(2)|PK
name|text
default_timezone|text
''',pk=False)
table('currencies','01_identity','ISO currency and minor-unit exponent; all money uses integers.', '''
code|char(3)|PK
name|text
minor_unit_exponent|smallint|CHECK:minor_unit_exponent BETWEEN 0 AND 4
''',pk=False)
table('users','01_identity','Authentication identity; a user can join several organizations.', '''
email|text|?|UQ
phone_e164|varchar(32)|?|UQ
password_hash|text|?
display_name|text
email_verified_at|timestamptz|?
phone_verified_at|timestamptz|?
status|text|='active'|CHECK:status IN ('invited','active','locked','closed')
mfa_secret_ref|text|?
last_login_at|timestamptz|?
''',checks=['email IS NOT NULL OR phone_e164 IS NOT NULL'])
table('tenant_identities','01_identity','Permanent, private tenant identity. Moving never replaces this ID.', '''
user_id|uuid|@users|?|UQ
public_tenant_number|text|UQ
legal_name_ciphertext|text
identity_fingerprint_hash|text|?|UQ
residency_country_code|char(2)|@countries.code
verification_status|text|='unverified'|CHECK:verification_status IN ('unverified','pending','verified','rejected','expired')
merged_into_identity_id|uuid|@tenant_identities|?
merged_at|timestamptz|?
''',checks=['merged_into_identity_id IS NULL OR merged_into_identity_id <> id'])
table('documents','01_identity','Encrypted private object reference; never public document URLs or raw IDs in logs.', '''
organization_id|uuid|@organizations|?
tenant_identity_id|uuid|@tenant_identities|?
uploaded_by_user_id|uuid|@users
storage_key|text|UQ
sha256|char(64)
mime_type|text
document_type|text
encryption_key_ref|text
retention_until|date|?
deleted_at|timestamptz|?
''')
table('payment_providers','01_identity','Provider adapter registry; Paystack is the initial adapter.', '''
code|text|UQ
display_name|text
adapter_key|text|UQ
''')
table('market_payment_capabilities','01_identity','Approved provider-country-currency-channel combinations; no universal Paystack assumption.', '''
provider_id|uuid|@payment_providers
country_code|char(2)|@countries.code
currency_code|char(3)|@currencies.code
channel|text
status|text|='disabled'|CHECK:status IN ('disabled','testing','approved','suspended')
supports_refunds|boolean|=false
supports_direct_settlement|boolean|=false
approved_at|timestamptz|?
''',uniques=[('provider_id','country_code','currency_code','channel')])

# 02. Platform operators are not landlord organization owners.
table('platform_roles','02_platform','Internal platform role definitions.', 'code|text|UQ\nname|text')
table('platform_admins','02_platform','Approved platform staff accounts.', '''
user_id|uuid|@users|UQ
status|text|='active'|CHECK:status IN ('active','disabled')
approved_by_admin_id|uuid|@platform_admins|?
''')
table('platform_admin_role_assignments','02_platform','Many platform roles per administrator.', '''
platform_admin_id|uuid|@platform_admins
platform_role_id|uuid|@platform_roles
''',uniques=[('platform_admin_id','platform_role_id')])
table('platform_audit_logs','02_platform','Append-only platform audit envelope; subject IDs are audit references, not ownership.', '''
platform_admin_id|uuid|@platform_admins|?
organization_id|uuid|@organizations|?
support_access_session_id|uuid|@support_access_sessions|?
action|text
subject_type|text
subject_id|uuid|?
request_id|uuid
redacted_context|jsonb|='{}'::jsonb
occurred_at|timestamptz
''',immutable=True,indexes=[('organization_id','occurred_at')])
table('support_tickets','02_platform','Organization support cases, separate from tenant maintenance requests.', '''
opened_by_membership_id|uuid|@organization_memberships
assigned_admin_id|uuid|@platform_admins|?
subject|text
status|text|='open'|CHECK:status IN ('open','in_progress','waiting','resolved','closed')
priority|text|='normal'|CHECK:priority IN ('low','normal','high','urgent')
closed_at|timestamptz|?
''',org=True)
table('support_messages','02_platform','Support conversation with explicitly identified author.', '''
support_ticket_id|uuid|@support_tickets
author_user_id|uuid|@users
body_ciphertext|text
attachment_document_id|uuid|@documents|?
''',org=True,immutable=True)
table('support_access_sessions','02_platform','Approved, scoped, expiring support access; never an unlogged global bypass.', '''
support_ticket_id|uuid|@support_tickets
platform_admin_id|uuid|@platform_admins
approved_by_membership_id|uuid|@organization_memberships
scope|jsonb
reason|text
starts_at|timestamptz
expires_at|timestamptz
revoked_at|timestamptz|?
''',org=True,checks=['expires_at > starts_at'])

# 03. Workspace permissions and verified business relationships.
table('organizations','03_workspaces','Landlord or agency workspace; billing state does not determine tenant behavior.', '''
name|text
kind|text|CHECK:kind IN ('individual_landlord','company','agency')
country_code|char(2)|@countries.code
default_currency_code|char(3)|@currencies.code
timezone|text
status|text|='onboarding'|CHECK:status IN ('onboarding','active','restricted','suspended','archived')
owner_user_id|uuid|@users
verification_status|text|='unverified'|CHECK:verification_status IN ('unverified','pending','verified','rejected','expired')
''')
table('organization_settings','03_workspaces','Typed financial defaults plus nonfinancial UI preferences.', '''
allocation_order|text|='oldest_due_first'|CHECK:allocation_order IN ('oldest_due_first','explicit')
timezone|text
grace_days|smallint|=0|CHECK:grace_days BETWEEN 0 AND 31
receipt_prefix|varchar(20)
preferences|jsonb|='{}'::jsonb
''',org=True,uniques=[('organization_id',)])
table('organization_memberships','03_workspaces','User access to a workspace; property grants further narrow access.', '''
user_id|uuid|@users
status|text|='invited'|CHECK:status IN ('invited','active','suspended','left')
joined_at|timestamptz|?
ended_at|timestamptz|?
''',org=True,uniques=[('organization_id','user_id')])
table('permissions','03_workspaces','Named permission catalog shared by role definitions.', 'code|text|UQ\ndescription|text')
table('organization_roles','03_workspaces','Workspace role definitions: owner, manager, finance, caretaker and owner viewer.', 'code|text\nname|text',org=True,uniques=[('organization_id','code')])
table('role_permissions','03_workspaces','Permission assignments for each workspace role.', '''
organization_role_id|uuid|@organization_roles
permission_id|uuid|@permissions
''',org=True,uniques=[('organization_id','organization_role_id','permission_id')])
table('membership_roles','03_workspaces','Multiple workspace roles per membership.', '''
membership_id|uuid|@organization_memberships
organization_role_id|uuid|@organization_roles
''',org=True,uniques=[('organization_id','membership_id','organization_role_id')])
table('organization_invitations','03_workspaces','Staff invitations with hashed, expiring, single-use tokens.', '''
invited_email|text|?
invited_phone|text|?
organization_role_id|uuid|@organization_roles
invited_by_membership_id|uuid|@organization_memberships
token_hash|text|UQ
expires_at|timestamptz
accepted_by_user_id|uuid|@users|?
accepted_at|timestamptz|?
revoked_at|timestamptz|?
''',org=True,checks=['invited_email IS NOT NULL OR invited_phone IS NOT NULL'])
table('organization_status_history','03_workspaces','Append-only workspace status changes and reason.', '''
from_status|text|?
to_status|text
reason|text
changed_by_user_id|uuid|@users
changed_at|timestamptz
''',org=True,immutable=True)
table('organization_deletion_requests','03_workspaces','Reviewable account closure; financial/legal holds prevent indiscriminate deletion.', '''
requested_by_membership_id|uuid|@organization_memberships
status|text|CHECK:status IN ('requested','reviewing','blocked','approved','completed','cancelled')
financial_hold_reason|text|?
retention_until|date|?
reviewed_by_admin_id|uuid|@platform_admins|?
completed_at|timestamptz|?
''',org=True)

# 04. SaaS payments never enter tenant rent collections.
table('plans','04_saas','Versioned public package identity; prices and entitlements are separate.', 'code|text|UQ\nname|text\nactive|boolean|=true')
table('plan_entitlements','04_saas','Named capabilities and unit/staff limits; NULL means unlimited.', '''
plan_id|uuid|@plans
feature_code|text
limit_value|bigint|?|CHECK:limit_value IS NULL OR limit_value >= 0
enabled|boolean|=true
''',uniques=[('plan_id','feature_code')])
table('plan_prices','04_saas','Effective-dated plan prices in each market and currency.', '''
plan_id|uuid|@plans
country_code|char(2)|@countries.code
billing_interval|text|CHECK:billing_interval IN ('month','year')
amount_minor|bigint|CHECK:amount_minor >= 0
valid_from|timestamptz
valid_until|timestamptz|?
''',money=True,checks=['valid_until IS NULL OR valid_until > valid_from'])
table('organization_subscriptions','04_saas','Workspace SaaS lifecycle; only one current subscription per workspace.', '''
plan_price_id|uuid|@plan_prices|CC
status|text|CHECK:status IN ('trialing','active','past_due','restricted','suspended','cancelled','archived')
trial_ends_at|timestamptz|?
current_period_start|timestamptz
current_period_end|timestamptz
grace_ends_at|timestamptz|?
cancel_at_period_end|boolean|=false
ended_at|timestamptz|?
''',org=True,money=True,checks=['current_period_end > current_period_start'])
table('subscription_events','04_saas','Immutable SaaS state and package change history.', '''
subscription_id|uuid|@organization_subscriptions
event_type|text
previous_plan_price_id|uuid|@plan_prices|?
new_plan_price_id|uuid|@plan_prices|?
occurred_at|timestamptz
reason|text|?
''',org=True,immutable=True)
table('subscription_usage','04_saas','Usage per subscription metric and period; not an unaudited cached unit count.', '''
subscription_id|uuid|@organization_subscriptions
metric_code|text
period_start|date
period_end|date
quantity|bigint|CHECK:quantity >= 0
measured_at|timestamptz
''',org=True,uniques=[('organization_id','subscription_id','metric_code','period_start')],checks=['period_end > period_start'])
table('subscription_invoices','04_saas','SaaS invoices belonging to RentWealth, not landlord rent invoices.', '''
subscription_id|uuid|@organization_subscriptions|CC
invoice_number|text
period_start|date
period_end|date
due_at|timestamptz
status|text|CHECK:status IN ('draft','issued','void')
issued_at|timestamptz|?
''',org=True,money=True,uniques=[('organization_id','invoice_number')])
table('subscription_invoice_lines','04_saas','Immutable issued-price snapshots, including prorations and discounts.', '''
subscription_invoice_id|uuid|@subscription_invoices|CC
description|text
line_kind|text|CHECK:line_kind IN ('plan','proration','addon','tax','discount')
amount_minor|bigint
''',org=True,money=True,checks=["(line_kind = 'discount' AND amount_minor <= 0) OR (line_kind <> 'discount' AND amount_minor >= 0)"])
table('subscription_payments','04_saas','Provider-confirmed payments to RentWealth merchant account; no rent payment FK.', '''
subscription_invoice_id|uuid|@subscription_invoices|CC
provider_id|uuid|@payment_providers
platform_merchant_key|text
provider_reference|text
amount_minor|bigint|CHECK:amount_minor > 0
status|text|CHECK:status IN ('pending','confirmed','failed','reversed')
confirmed_at|timestamptz|?
''',org=True,money=True,uniques=[('provider_id','platform_merchant_key','provider_reference')])

# 05. Owners and physical inventory are distinct from management access.
table('property_owners','05_properties','Actual owners represented by an agency; portal membership can be read-only.', '''
display_name|text
kind|text|CHECK:kind IN ('person','company')
portal_membership_id|uuid|@organization_memberships|?
contact_document_id|uuid|@documents|?
''',org=True)
table('properties','05_properties','A property keeps its country, local currency and timezone.', '''
name|text
country_code|char(2)|@countries.code
timezone|text
address|jsonb
management_started_on|date
management_ended_on|date|?
verification_status|text|='unverified'|CHECK:verification_status IN ('unverified','pending','verified','rejected','expired')
''',org=True,money=True)
table('property_ownerships','05_properties','Effective-dated ownership shares; total may not exceed 100%.', '''
property_id|uuid|@properties
property_owner_id|uuid|@property_owners
share_basis_points|integer|CHECK:share_basis_points BETWEEN 1 AND 10000
starts_on|date
ends_on|date|?
''',org=True,checks=['ends_on IS NULL OR ends_on > starts_on'])
table('property_access_grants','05_properties','Membership access narrowed to named properties and capability.', '''
property_id|uuid|@properties
membership_id|uuid|@organization_memberships
capability|text|CHECK:capability IN ('view','manage','finance')
granted_by_membership_id|uuid|@organization_memberships
revoked_at|timestamptz|?
''',org=True,uniques=[('organization_id','property_id','membership_id','capability')])
table('unit_types','05_properties','Configurable studios, 1BR, 2BR, commercial and other setups.', '''
code|text
name|text
bedrooms|smallint|?|CHECK:bedrooms IS NULL OR bedrooms >= 0
bathrooms|numeric(4,1)|?|CHECK:bathrooms IS NULL OR bathrooms >= 0
''',org=True,uniques=[('organization_id','code')])
table('units','05_properties','Physical inventory; occupancy derives from dated assignments and reservations.', '''
property_id|uuid|@properties|CC
unit_type_id|uuid|@unit_types
unit_number|text
physical_status|text|='ready'|CHECK:physical_status IN ('ready','maintenance','retired')
floor_label|text|?
''',org=True,money=True,uniques=[('organization_id','property_id','unit_number')])
table('unit_rates','05_properties','Effective-dated advertised rent; accepted lease terms remain immutable snapshots.', '''
unit_id|uuid|@units|CC
rent_minor|bigint|CHECK:rent_minor > 0
deposit_required_minor|bigint|CHECK:deposit_required_minor >= 0
valid_from|date
valid_until|date|?
''',org=True,money=True,checks=['valid_until IS NULL OR valid_until > valid_from'])
table('property_payout_routes','05_properties','Approved owner/payout routing for an agency property; source funds are not pooled across unrelated owners.', '''
property_id|uuid|@properties|CC
property_owner_id|uuid|@property_owners|?
payout_account_id|uuid|@payout_accounts|CC
share_basis_points|integer|CHECK:share_basis_points BETWEEN 1 AND 10000
starts_on|date
ends_on|date|?
approved_by_membership_id|uuid|@organization_memberships
''',org=True,money=True,checks=['ends_on IS NULL OR ends_on > starts_on'])

# 06. Local customer records point at a private portable identity; leases never overwrite old units.
table('tenant_profiles','06_tenancies','Landlord-local customer record linked to a portable tenant with verified onboarding.', '''
tenant_identity_id|uuid|@tenant_identities
customer_number|text
display_name|text
status|text|='active'|CHECK:status IN ('invited','active','inactive','blocked')
identity_link_verified_at|timestamptz|?
''',org=True,uniques=[('organization_id','tenant_identity_id'),('organization_id','customer_number')])
table('leases','06_tenancies','Contract identity. Renewal creates a new term; transfer can create a linked replacement lease.', '''
lease_number|text
status|text|='draft'|CHECK:status IN ('draft','offered','accepted','active','ended','cancelled')
starts_on|date
ends_on|date|?
previous_lease_id|uuid|@leases|?|CC
accepted_document_id|uuid|@documents|?
activated_at|timestamptz|?
ended_at|timestamptz|?
''',org=True,money=True,uniques=[('organization_id','lease_number')],checks=['ends_on IS NULL OR ends_on > starts_on','previous_lease_id IS NULL OR previous_lease_id <> id'])
table('lease_parties','06_tenancies','Tenant, co-tenant or guarantor; explicit shares prevent duplicate full-rent scoring.', '''
lease_id|uuid|@leases
tenant_profile_id|uuid|@tenant_profiles
party_role|text|CHECK:party_role IN ('primary_tenant','co_tenant','guarantor')
rent_share_basis_points|integer|CHECK:rent_share_basis_points BETWEEN 0 AND 10000
starts_on|date
ends_on|date|?
accepted_at|timestamptz|?
''',org=True,checks=['ends_on IS NULL OR ends_on > starts_on',"party_role <> 'guarantor' OR rent_share_basis_points = 0"])
table('lease_terms','06_tenancies','Accepted, effective-dated financial snapshots; rent changes never rewrite past deadlines.', '''
lease_id|uuid|@leases|CC
version|integer|CHECK:version > 0
valid_from|date
valid_until|date|?
monthly_rent_minor|bigint|CHECK:monthly_rent_minor > 0
deposit_required_minor|bigint|CHECK:deposit_required_minor >= 0
due_day|smallint|CHECK:due_day BETWEEN 1 AND 31
grace_days|smallint|=0|CHECK:grace_days BETWEEN 0 AND 31
payment_mode|text|CHECK:payment_mode IN ('flexible_portions','agreed_installments')
proration_basis|text|CHECK:proration_basis IN ('actual_calendar_days','thirty_day','none')
accepted_at|timestamptz|?
accepted_by_user_id|uuid|@users|?
''',org=True,money=True,uniques=[('organization_id','lease_id','version')],checks=['valid_until IS NULL OR valid_until > valid_from'])
table('unit_assignments','06_tenancies','Half-open occupancy [start,end); database prevents overlapping reservations/occupancy.', '''
lease_id|uuid|@leases|CC
unit_id|uuid|@units|CC
status|text|CHECK:status IN ('reserved','active','ended','cancelled')
starts_on|date
ends_on|date|?
reservation_expires_at|timestamptz|?
''',org=True,money=True,checks=['ends_on IS NULL OR ends_on > starts_on'])
table('lease_invitations','06_tenancies','Tenant lease invitation, independent of staff invitations.', '''
lease_id|uuid|@leases
tenant_profile_id|uuid|@tenant_profiles
token_hash|text|UQ
expires_at|timestamptz
accepted_at|timestamptz|?
revoked_at|timestamptz|?
''',org=True)
table('installment_plans','06_tenancies','Approved dates and amounts for a tenant share; approvals must precede affected deadlines.', '''
lease_term_id|uuid|@lease_terms|CC
tenant_profile_id|uuid|@tenant_profiles
period_start|date
period_end|date
status|text|CHECK:status IN ('proposed','accepted','superseded','cancelled')
accepted_by_user_id|uuid|@users|?
accepted_at|timestamptz|?
approved_by_membership_id|uuid|@organization_memberships|?
''',org=True,money=True,checks=['period_end > period_start'])
table('installment_milestones','06_tenancies','Milestones sum to the accepted tenant rent share for that period.', '''
installment_plan_id|uuid|@installment_plans|CC
sequence|smallint|CHECK:sequence > 0
due_at|timestamptz
amount_minor|bigint|CHECK:amount_minor > 0
grace_ends_at|timestamptz
''',org=True,money=True,uniques=[('organization_id','installment_plan_id','sequence')],checks=['grace_ends_at >= due_at'])
table('unit_transfers','06_tenancies','Approved same-workspace, same-currency unit upgrade/downgrade; current lease survives failure.', '''
tenant_profile_id|uuid|@tenant_profiles
old_assignment_id|uuid|@unit_assignments|CC
new_assignment_id|uuid|@unit_assignments|?|CC
target_unit_id|uuid|@units|CC
effective_on|date
status|text|CHECK:status IN ('requested','quoted','accepted','reserved','ready','completed','cancelled','expired')
approved_by_membership_id|uuid|@organization_memberships|?
accepted_by_user_id|uuid|@users|?
accepted_quote_id|uuid|@transfer_quotes|?
reservation_expires_at|timestamptz|?
completed_at|timestamptz|?
idempotency_key|text
''',org=True,money=True,uniques=[('organization_id','idempotency_key')],checks=['new_assignment_id IS NULL OR new_assignment_id <> old_assignment_id'])
table('transfer_quotes','06_tenancies','Versioned transfer proposal; sums are line items, not silently overwritten balance columns.', '''
unit_transfer_id|uuid|@unit_transfers|CC
version|integer|CHECK:version > 0
old_term_id|uuid|@lease_terms|CC
new_term_id|uuid|@lease_terms|?|CC
proration_basis|text|CHECK:proration_basis IN ('actual_calendar_days','thirty_day','none')
expires_at|timestamptz
accepted_at|timestamptz|?
superseded_at|timestamptz|?
''',org=True,money=True,uniques=[('organization_id','unit_transfer_id','version')])
table('transfer_quote_lines','06_tenancies','Explicit old/new rent, credit, deposit top-up, refund and deduction calculations.', '''
transfer_quote_id|uuid|@transfer_quotes|CC
line_kind|text|CHECK:line_kind IN ('old_rent','new_rent','prepaid_credit','deposit_transfer','deposit_topup','refund','deduction')
description|text
period_start|date|?
period_end|date|?
signed_amount_minor|bigint
''',org=True,money=True)
table('lease_closeouts','06_tenancies','Final statement, inspection and debt retention; end of lease does not mean debt deletion.', '''
lease_id|uuid|@leases|CC
unit_assignment_id|uuid|@unit_assignments|CC
unit_transfer_id|uuid|@unit_transfers|?|CC
inspection_document_id|uuid|@documents|?
status|text|CHECK:status IN ('draft','disputed','agreed','completed')
handover_on|date
approved_by_membership_id|uuid|@organization_memberships|?
tenant_accepted_at|timestamptz|?
completed_at|timestamptz|?
''',org=True,money=True)

# 07. A line is a charge; its obligations define the actual deadlines to score.
table('billing_runs','07_billing','Idempotent periodic billing execution; retries never create duplicate rent.', '''
period_start|date
period_end|date
run_key|text
status|text|CHECK:status IN ('queued','running','completed','failed')
started_at|timestamptz|?
completed_at|timestamptz|?
''',org=True,uniques=[('organization_id','run_key')])
table('invoices','07_billing','Tenant share invoice; balances are derived from charges, corrections and verified allocations.', '''
tenant_profile_id|uuid|@tenant_profiles
lease_id|uuid|@leases|CC
unit_assignment_id|uuid|@unit_assignments|CC
lease_term_id|uuid|@lease_terms|CC
billing_run_id|uuid|@billing_runs|?
invoice_number|text
period_start|date
period_end|date
status|text|='draft'|CHECK:status IN ('draft','issued','void')
issued_at|timestamptz|?
billing_key|text
''',org=True,money=True,uniques=[('organization_id','invoice_number'),('organization_id','billing_key')],checks=['period_end > period_start'])
table('invoice_lines','07_billing','Rent, utility, deposit and fees stay distinct; only eligible rent enters the score.', '''
invoice_id|uuid|@invoices|CC
line_number|smallint|CHECK:line_number > 0
charge_kind|text|CHECK:charge_kind IN ('rent','utility','deposit','late_fee','service_fee','other')
description|text
subtotal_minor|bigint|CHECK:subtotal_minor >= 0
tax_minor|bigint|=0|CHECK:tax_minor >= 0
period_start|date|?
period_end|date|?
''',org=True,money=True,uniques=[('organization_id','invoice_id','line_number')])
table('payment_obligations','07_billing','Scorable amount due per milestone and debtor; unpaid portions age even with no payment.', '''
invoice_line_id|uuid|@invoice_lines|CC
tenant_profile_id|uuid|@tenant_profiles
installment_milestone_id|uuid|@installment_milestones|?|CC
due_at|timestamptz
grace_ends_at|timestamptz
amount_minor|bigint|CHECK:amount_minor > 0
credit_eligible|boolean|=false
status|text|='active'|CHECK:status IN ('active','void')
''',org=True,money=True,checks=['grace_ends_at >= due_at'],indexes=[('organization_id','tenant_profile_id','due_at')])
table('credit_notes','07_billing','Approved credit corrections; never edit issued original charge/payment history.', '''
invoice_id|uuid|@invoices|CC
note_number|text
reason|text
approved_by_membership_id|uuid|@organization_memberships
issued_at|timestamptz
''',org=True,money=True,immutable=True,uniques=[('organization_id','note_number')])
table('obligation_adjustments','07_billing','Signed append-only correction, with valid and recorded dates for reproducible scoring.', '''
payment_obligation_id|uuid|@payment_obligations|CC
credit_note_id|uuid|@credit_notes|?|CC
signed_amount_minor|bigint|CHECK:signed_amount_minor <> 0
reason|text
effective_at|timestamptz
approved_by_membership_id|uuid|@organization_memberships
''',org=True,money=True,immutable=True)

# 08. Collection confirmation, allocation, bank settlement and funding provenance are separate.
table('provider_accounts','08_payments','Landlord collection adapter; secret-manager references only.', '''
provider_id|uuid|@payment_providers
provider_account_reference|text
country_code|char(2)|@countries.code
credentials_secret_ref|text
webhook_secret_ref|text
status|text|CHECK:status IN ('pending','verified','suspended','closed')
verified_at|timestamptz|?
''',org=True,uniques=[('provider_id','provider_account_reference')])
table('payout_accounts','08_payments','Verified destination; account/token details are encrypted, not raw bank credentials.', '''
provider_account_id|uuid|@provider_accounts
destination_type|text|CHECK:destination_type IN ('bank','mobile_money')
account_token_ciphertext|text
display_last_four|varchar(4)|?
status|text|CHECK:status IN ('pending','verified','suspended','closed')
verified_at|timestamptz|?
''',org=True,money=True)
table('collection_references','08_payments','Permanent reference per lease assignment and tenant; never reassign old references.', '''
provider_account_id|uuid|@provider_accounts
unit_assignment_id|uuid|@unit_assignments|CC
tenant_profile_id|uuid|@tenant_profiles
reference|text
channel|text
active_from|timestamptz
retired_at|timestamptz|?
''',org=True,money=True,uniques=[('provider_account_id','reference')])
table('payment_intents','08_payments','Idempotent initiated collection; not evidence that money arrived.', '''
provider_account_id|uuid|@provider_accounts
tenant_profile_id|uuid|@tenant_profiles
invoice_id|uuid|@invoices|?|CC
collection_reference_id|uuid|@collection_references|?|CC
amount_minor|bigint|CHECK:amount_minor > 0
idempotency_key|text
provider_reference|text|?
channel|text
status|text|CHECK:status IN ('initiated','pending','confirmed','failed','expired')
expires_at|timestamptz|?
''',org=True,money=True,uniques=[('organization_id','idempotency_key')])
table('provider_webhook_events','08_payments','Verified provider inbox with duplicate guard and immutable evidence hash.', '''
provider_account_id|uuid|@provider_accounts
provider_event_key|text
event_type|text
provider_reference|text|?
payload_sha256|char(64)
payload_document_id|uuid|@documents|?
signature_verified_at|timestamptz|?
received_at|timestamptz
processed_at|timestamptz|?
processing_status|text|CHECK:processing_status IN ('received','verified','processed','rejected','failed')
last_error_code|text|?
''',org=True,uniques=[('provider_account_id','provider_event_key')])
table('payments','08_payments','Observed cash movement; unmatched third-party payments may have no tenant until verified matching.', '''
provider_account_id|uuid|@provider_accounts
property_id|uuid|@properties|?|CC
payment_intent_id|uuid|@payment_intents|?|CC
collection_reference_id|uuid|@collection_references|?|CC
tenant_profile_id|uuid|@tenant_profiles|?
provider_reference|text
amount_minor|bigint|CHECK:amount_minor > 0
status|text|CHECK:status IN ('pending','confirmed','failed')
funding_source|text|CHECK:funding_source IN ('tenant','family','employer','lender','unknown')
provider_paid_at|timestamptz|?
verified_at|timestamptz|?
confirmation_event_id|uuid|@provider_webhook_events|?
matched_by_membership_id|uuid|@organization_memberships|?
match_reason|text|?
''',org=True,money=True,uniques=[('provider_account_id','provider_reference')],checks=["status <> 'confirmed' OR (provider_paid_at IS NOT NULL AND verified_at IS NOT NULL)"])
table('payment_matching_events','08_payments','Immutable matching/reassignment audit for bad references and family/employer payers.', '''
payment_id|uuid|@payments
from_property_id|uuid|@properties|?
to_property_id|uuid|@properties
from_tenant_profile_id|uuid|@tenant_profiles|?
to_tenant_profile_id|uuid|@tenant_profiles
actor_membership_id|uuid|@organization_memberships
evidence_document_id|uuid|@documents|?
reason|text
matched_at|timestamptz
''',org=True,immutable=True)
table('payment_allocations','08_payments','Append-only apply/release entries; no payment or obligation can be overallocated.', '''
payment_id|uuid|@payments|CC
payment_obligation_id|uuid|@payment_obligations|CC
unit_transfer_id|uuid|@unit_transfers|?|CC
entry_type|text|CHECK:entry_type IN ('apply','release')
amount_minor|bigint|CHECK:amount_minor > 0
reverses_allocation_id|uuid|@payment_allocations|?|CC
allocation_key|text
effective_at|timestamptz
''',org=True,money=True,immutable=True,uniques=[('organization_id','allocation_key')],checks=["(entry_type = 'apply' AND reverses_allocation_id IS NULL) OR (entry_type = 'release' AND reverses_allocation_id IS NOT NULL)"])
table('payment_reversals','08_payments','Confirmed reversal/chargeback; release affected allocations in the same transaction.', '''
payment_id|uuid|@payments|CC
provider_event_id|uuid|@provider_webhook_events
amount_minor|bigint|CHECK:amount_minor > 0
reason|text
effective_at|timestamptz
''',org=True,money=True,immutable=True,uniques=[('organization_id','provider_event_id')])
table('receipts','08_payments','Immutable confirmed-payment receipts; correction references supersede rather than overwrite.', '''
payment_id|uuid|@payments|CC
tenant_profile_id|uuid|@tenant_profiles
receipt_number|text
amount_minor|bigint|CHECK:amount_minor > 0
issued_at|timestamptz
artifact_document_id|uuid|@documents|?
supersedes_receipt_id|uuid|@receipts|?
''',org=True,money=True,immutable=True,uniques=[('organization_id','receipt_number')])
table('settlements','08_payments','Provider payout batch; does not determine the tenant paid date.', '''
provider_account_id|uuid|@provider_accounts
payout_account_id|uuid|@payout_accounts|CC
provider_settlement_reference|text
gross_minor|bigint|NOTE:Signed; reversal batches may debit the merchant.
fees_minor|bigint
net_minor|bigint
status|text|CHECK:status IN ('pending','paid','failed','reconciling','reconciled')
paid_at|timestamptz|?
reconciled_by_membership_id|uuid|@organization_memberships|?
''',org=True,money=True,uniques=[('provider_account_id','provider_settlement_reference')],checks=['gross_minor = fees_minor + net_minor'])
table('settlement_items','08_payments','Maps each collection or reversal to payout evidence and disclosed fees.', '''
settlement_id|uuid|@settlements|CC
payment_id|uuid|@payments|CC
provider_item_reference|text
payment_reversal_id|uuid|@payment_reversals|?|CC
item_kind|text|CHECK:item_kind IN ('collection','reversal','adjustment')
gross_minor|bigint
fee_minor|bigint
''',org=True,money=True,uniques=[('organization_id','settlement_id','provider_item_reference')])

# 09. Operational subledgers reconcile to a per-currency double-entry journal.
table('ledger_accounts','09_accounting','Per-workspace, per-currency chart of accounts; no cross-currency balancing.', '''
account_code|text
account_name|text
account_class|text|CHECK:account_class IN ('asset','liability','equity','income','expense')
tenant_profile_id|uuid|@tenant_profiles|?
lease_id|uuid|@leases|?|CC
active|boolean|=true
''',org=True,money=True,uniques=[('organization_id','currency_code','account_code')])
table('journal_entries','09_accounting','Posted balanced journal headers are immutable; corrections post linked reversals.', '''
business_key|text
entry_kind|text|CHECK:entry_kind IN ('charge','collection','allocation','settlement','fee','refund','reversal','deposit','transfer','opening','correction')
status|text|='draft'|CHECK:status IN ('draft','posted')
effective_at|timestamptz
posted_at|timestamptz|?
payment_id|uuid|@payments|?|CC
invoice_id|uuid|@invoices|?|CC
settlement_id|uuid|@settlements|?|CC
refund_id|uuid|@refunds|?|CC
unit_transfer_id|uuid|@unit_transfers|?|CC
reverses_journal_entry_id|uuid|@journal_entries|?|CC
description|text
created_by_membership_id|uuid|@organization_memberships|?
''',org=True,money=True,uniques=[('organization_id','business_key')],checks=["status <> 'posted' OR posted_at IS NOT NULL",'num_nonnulls(payment_id, invoice_id, settlement_id, refund_id, unit_transfer_id) <= 1'])
table('journal_postings','09_accounting','Positive debit or credit lines; deferred constraint enforces balanced posted journals.', '''
journal_entry_id|uuid|@journal_entries|CC
ledger_account_id|uuid|@ledger_accounts|CC
side|text|CHECK:side IN ('debit','credit')
amount_minor|bigint|CHECK:amount_minor > 0
line_number|integer|CHECK:line_number > 0
''',org=True,money=True,uniques=[('organization_id','journal_entry_id','line_number')])
table('deposit_accounts','09_accounting','Lease-specific deposit liability, separate from rent and credit score inputs.', '''
tenant_profile_id|uuid|@tenant_profiles
lease_id|uuid|@leases|CC
ledger_account_id|uuid|@ledger_accounts|CC|UQ
required_minor|bigint|CHECK:required_minor >= 0
status|text|CHECK:status IN ('open','closing','closed')
''',org=True,money=True,uniques=[('organization_id','tenant_profile_id','lease_id')])
table('refunds','09_accounting','Overpayment refund or deposit return; a deposit return does not undo paid-rent history.', '''
payment_id|uuid|@payments|?|CC
deposit_account_id|uuid|@deposit_accounts|?|CC
provider_account_id|uuid|@provider_accounts
provider_refund_reference|text|?
idempotency_key|text
amount_minor|bigint|CHECK:amount_minor > 0
status|text|CHECK:status IN ('requested','approved','processing','succeeded','failed','cancelled')
reason|text
approved_by_membership_id|uuid|@organization_memberships|?
confirmed_at|timestamptz|?
''',org=True,money=True,uniques=[('organization_id','idempotency_key')],checks=['num_nonnulls(payment_id, deposit_account_id) = 1',"status <> 'succeeded' OR confirmed_at IS NOT NULL"])
table('deposit_movements','09_accounting','Append-only deposit funding, agreed deductions, returns and paired same-owner transfers.', '''
deposit_account_id|uuid|@deposit_accounts|CC
movement_kind|text|CHECK:movement_kind IN ('funding','topup','deduction','refund','transfer_in','transfer_out','correction')
signed_amount_minor|bigint|CHECK:signed_amount_minor <> 0
source_allocation_id|uuid|@payment_allocations|?|CC|UQ
refund_id|uuid|@refunds|?|CC
unit_transfer_id|uuid|@unit_transfers|?|CC
journal_entry_id|uuid|@journal_entries|CC
effective_at|timestamptz
reason|text
''',org=True,money=True,immutable=True)

# 10. Published policy versions, monthly evidence and immutable score computations.
table('tenant_verifications','10_credit','Private country-specific identity verification and expiry; no raw national ID fields.', '''
tenant_identity_id|uuid|@tenant_identities
country_code|char(2)|@countries.code
verification_type|text
evidence_document_id|uuid|@documents
provider_reference|text|?
status|text|CHECK:status IN ('pending','verified','rejected','expired')
reviewed_by_admin_id|uuid|@platform_admins|?
verified_at|timestamptz|?
expires_at|timestamptz|?
''')
table('score_policy_versions','10_credit','Immutable once published; deck point model is a draft, not a bank/FICO model.', '''
policy_code|text
version|integer|CHECK:version > 0
country_code|char(2)|@countries.code
status|text|='draft'|CHECK:status IN ('draft','published','retired')
baseline_score|integer|=500
floor_score|integer|=300
ceiling_score|integer|=850
minimum_verified_months|smallint|=6|CHECK:minimum_verified_months >= 0
inactive_after_days|integer|=60|CHECK:inactive_after_days > 0
decay_interval_days|integer|?|CHECK:decay_interval_days IS NULL OR decay_interval_days > 0
decay_step_points|integer|?|CHECK:decay_step_points IS NULL OR decay_step_points > 0
decay_direction|text|='above_baseline_only'|CHECK:decay_direction IN ('above_baseline_only','toward_baseline')
lender_funded_positive_points|boolean|=false
effective_from|timestamptz|?
published_at|timestamptz|?
approved_by_admin_id|uuid|@platform_admins|?
algorithm_hash|char(64)
''',uniques=[('policy_code','version')],checks=['floor_score <= baseline_score AND baseline_score <= ceiling_score',"status <> 'published' OR (published_at IS NOT NULL AND effective_from IS NOT NULL AND approved_by_admin_id IS NOT NULL)"])
table('score_rules','10_credit','One winning outcome per tenant month; all portions on time count as on-time rent.', '''
score_policy_version_id|uuid|@score_policy_versions
rule_code|text|CHECK:rule_code IN ('full_on_time','plan_met','within_grace','late','arrears_carried','funded_no_reward','inactivity')
priority|integer|CHECK:priority > 0
points_delta|integer
description|text
''',uniques=[('score_policy_version_id','rule_code'),('score_policy_version_id','priority')])
table('credit_market_rules','10_credit','Minimum realistic rent and grace policy in local currency; never compare nominal KES with GBP.', '''
score_policy_version_id|uuid|@score_policy_versions
minimum_monthly_rent_minor|bigint|CHECK:minimum_monthly_rent_minor >= 0
grace_tier_days|smallint|CHECK:grace_tier_days BETWEEN 0 AND 31
''',money=True,uniques=[('score_policy_version_id','currency_code')])
table('credit_accounts','10_credit','Permanent portable score account. Current snapshot is a pointer to evidence, not an editable points total.', '''
tenant_identity_id|uuid|@tenant_identities|UQ
home_country_code|char(2)|@countries.code
current_snapshot_id|uuid|@score_snapshots|?
status|text|='building'|CHECK:status IN ('building','active','review','inactive','closed')
last_verified_activity_at|timestamptz|?
''')
table('credit_cycles','10_credit','One canonical monthly assessment per tenant, across multiple leases; source corrections create a revision.', '''
credit_account_id|uuid|@credit_accounts
score_policy_version_id|uuid|@score_policy_versions
period_start|date
period_end|date
revision|integer|CHECK:revision > 0
status|text|CHECK:status IN ('provisional','under_review','final')
facts_as_of|timestamptz
verified_month|boolean|=false
supersedes_cycle_id|uuid|@credit_cycles|?
superseded_at|timestamptz|?
finalized_at|timestamptz|?
outcome_rule_id|uuid|@score_rules|?
''',uniques=[('credit_account_id','period_start','revision')],checks=['period_start = date_trunc(\'month\',period_start)::date',"period_end = (period_start + INTERVAL '1 month')::date",'supersedes_cycle_id IS NULL OR supersedes_cycle_id <> id'])
table('credit_cycle_inputs','10_credit','Immutable source facts per rent obligation, with verification snapshots and money provenance.', '''
credit_cycle_id|uuid|@credit_cycles
payment_obligation_id|uuid|@payment_obligations|CC
tenant_profile_id|uuid|@tenant_profiles
amount_due_minor|bigint|CHECK:amount_due_minor >= 0
paid_on_time_minor|bigint|CHECK:paid_on_time_minor >= 0
paid_in_grace_minor|bigint|CHECK:paid_in_grace_minor >= 0
paid_late_minor|bigint|CHECK:paid_late_minor >= 0
unpaid_minor|bigint|CHECK:unpaid_minor >= 0
lender_funded_minor|bigint|=0|CHECK:lender_funded_minor >= 0
days_late|integer|CHECK:days_late >= 0
landlord_verified|boolean
property_verified|boolean
tenant_verified|boolean
payment_mode|text|CHECK:payment_mode IN ('flexible_portions','agreed_installments')
all_milestones_met|boolean
arrears_carried|boolean
source_digest|char(64)
''',org=True,money=True,immutable=True,uniques=[('organization_id','credit_cycle_id','payment_obligation_id')],checks=['amount_due_minor = paid_on_time_minor + paid_in_grace_minor + paid_late_minor + unpaid_minor','lender_funded_minor <= paid_on_time_minor + paid_in_grace_minor + paid_late_minor'])
table('credit_input_payments','10_credit','Links point-in-time rent evidence to exact verified payment allocations.', '''
credit_cycle_input_id|uuid|@credit_cycle_inputs|CC
payment_allocation_id|uuid|@payment_allocations|CC
amount_minor|bigint|CHECK:amount_minor > 0
effective_paid_at|timestamptz
funding_source|text
''',org=True,money=True,immutable=True,uniques=[('organization_id','credit_cycle_input_id','payment_allocation_id')])
table('credit_recalculation_runs','10_credit','New deterministic event stream after corrections; old streams/reports remain auditable.', '''
credit_account_id|uuid|@credit_accounts
score_policy_version_id|uuid|@score_policy_versions
reason|text
trigger_dispute_id|uuid|@credit_disputes|?
status|text|CHECK:status IN ('pending','running','completed','failed')
source_cutoff_at|timestamptz
algorithm_hash|char(64)
completed_at|timestamptz|?
''')
table('credit_score_events','10_credit','Append-only ordered point ledger; clamp every event to its policy floor/ceiling.', '''
credit_account_id|uuid|@credit_accounts
recalculation_run_id|uuid|@credit_recalculation_runs
credit_cycle_id|uuid|@credit_cycles|?
score_rule_id|uuid|@score_rules
sequence|integer|CHECK:sequence > 0
event_kind|text|CHECK:event_kind IN ('cycle_result','inactivity')
computed_delta|integer
previous_score|integer
result_score|integer
effective_at|timestamptz
evidence_digest|char(64)
''',immutable=True,uniques=[('recalculation_run_id','sequence'),('recalculation_run_id','credit_cycle_id')],checks=["(event_kind = 'cycle_result' AND credit_cycle_id IS NOT NULL) OR (event_kind = 'inactivity' AND credit_cycle_id IS NULL)"])
table('score_snapshots','10_credit','Immutable explainable score result tied to policy, cutoff, run and evidence digest.', '''
credit_account_id|uuid|@credit_accounts
score_policy_version_id|uuid|@score_policy_versions
recalculation_run_id|uuid|@credit_recalculation_runs
last_event_id|uuid|@credit_score_events|?
score|integer
verified_month_count|integer|CHECK:verified_month_count >= 0
has_active_arrears|boolean
is_stale|boolean
facts_as_of|timestamptz
calculated_at|timestamptz
source_digest|char(64)
''',immutable=True)
table('credit_disputes','10_credit','Tenant challenge to scoring; reviewers correct evidence then replay the score stream.', '''
credit_account_id|uuid|@credit_accounts
credit_cycle_id|uuid|@credit_cycles|?
opened_by_user_id|uuid|@users
evidence_document_id|uuid|@documents|?
reason|text
status|text|CHECK:status IN ('open','investigating','resolved','rejected','withdrawn')
reviewed_by_admin_id|uuid|@platform_admins|?
resolution_document_id|uuid|@documents|?
resolved_at|timestamptz|?
''')
table('credit_risk_flags','10_credit','Time-bounded review holds for evidence inconsistencies or collusion; not a free-form score edit.', '''
credit_account_id|uuid|@credit_accounts
source_organization_id|uuid|@organizations|?
flag_code|text
status|text|CHECK:status IN ('open','reviewing','cleared','confirmed')
evidence_document_id|uuid|@documents|?
raised_by_admin_id|uuid|@platform_admins|?
resolved_by_admin_id|uuid|@platform_admins|?
resolved_at|timestamptz|?
''')

# 11. Tenant-controlled reports and external recipients; no lending product.
table('tenant_consents','11_reports','Versioned purpose, recipient, data scope and expiry; revocation is explicit and audited.', '''
tenant_identity_id|uuid|@tenant_identities
purpose|text|CHECK:purpose IN ('rental_screening','credit_assessment','report_sharing')
notice_version|text
data_scope|jsonb
granted_by_user_id|uuid|@users
granted_at|timestamptz
expires_at|timestamptz|?
revoked_at|timestamptz|?
evidence_document_id|uuid|@documents|?
''',checks=['expires_at IS NULL OR expires_at > granted_at'])
table('credit_reports','11_reports','Immutable report snapshot, including policy identity and corrected/superseded report linkage.', '''
tenant_identity_id|uuid|@tenant_identities
score_snapshot_id|uuid|@score_snapshots
report_number|text|UQ
report_digest|char(64)
artifact_document_id|uuid|@documents
issued_at|timestamptz
valid_until|timestamptz
supersedes_report_id|uuid|@credit_reports|?
''',immutable=True,checks=['valid_until > issued_at'])
table('report_share_grants','11_reports','Hashed single report access token, consent-bound recipient, expiry and revocation.', '''
credit_report_id|uuid|@credit_reports
tenant_consent_id|uuid|@tenant_consents
token_hash|text|UQ
expires_at|timestamptz
revoked_at|timestamptz|?
created_by_user_id|uuid|@users
''')
table('report_access_logs','11_reports','Immutable disclosure audit; evidence access does not grant bulk identity/profile access.', '''
report_share_grant_id|uuid|@report_share_grants
accessed_by_user_id|uuid|@users|?
accessed_at|timestamptz
outcome|text|CHECK:outcome IN ('allowed','expired','revoked','denied')
request_id|uuid
''',immutable=True)

# 12. Operational cases, deliveries and durable processing.
table('payment_disputes','12_operations','Payment/date disputes require evidence; submitting a dispute never edits paid dates.', '''
tenant_profile_id|uuid|@tenant_profiles
payment_id|uuid|@payments|?
payment_obligation_id|uuid|@payment_obligations|?
opened_by_user_id|uuid|@users
evidence_document_id|uuid|@documents|?
reason|text
status|text|CHECK:status IN ('open','investigating','resolved','rejected','withdrawn')
reviewed_by_membership_id|uuid|@organization_memberships|?
resolved_at|timestamptz|?
''',org=True,checks=['num_nonnulls(payment_id,payment_obligation_id) >= 1'])
table('verified_payment_date_corrections','12_operations','Append-only approved provider/bank timing evidence, replayable by credit engine.', '''
payment_id|uuid|@payments
payment_dispute_id|uuid|@payment_disputes
effective_paid_at|timestamptz
evidence_document_id|uuid|@documents
approved_by_membership_id|uuid|@organization_memberships
reason|text
''',org=True,immutable=True)
table('maintenance_requests','12_operations','Tenant service route attached to an assignment; independent of lender participation.', '''
tenant_profile_id|uuid|@tenant_profiles
unit_assignment_id|uuid|@unit_assignments
assigned_membership_id|uuid|@organization_memberships|?
subject|text
description|text
priority|text|CHECK:priority IN ('low','normal','high','urgent')
status|text|CHECK:status IN ('open','assigned','in_progress','resolved','closed')
resolved_at|timestamptz|?
tenant_confirmed_at|timestamptz|?
''',org=True)
table('maintenance_updates','12_operations','Service history and evidence, never changes an agreed rent deadline implicitly.', '''
maintenance_request_id|uuid|@maintenance_requests
author_user_id|uuid|@users
message|text
document_id|uuid|@documents|?
''',org=True,immutable=True)
table('notification_templates','12_operations','Versioned channel/language content; no hardcoded Kenyan billing date.', '''
code|text
version|integer|CHECK:version > 0
channel|text|CHECK:channel IN ('sms','email','whatsapp','push')
locale|text
body_template|text
''',uniques=[('code','version','channel','locale')])
table('notifications','12_operations','Reminders and receipts carry deduplication keys and point to source records.', '''
tenant_profile_id|uuid|@tenant_profiles|?
recipient_user_id|uuid|@users|?
template_id|uuid|@notification_templates
payment_obligation_id|uuid|@payment_obligations|?
receipt_id|uuid|@receipts|?
scheduled_at|timestamptz
deduplication_key|text
status|text|CHECK:status IN ('queued','sent','failed','cancelled')
redacted_variables|jsonb|='{}'::jsonb
''',org=True,uniques=[('organization_id','deduplication_key')],checks=['num_nonnulls(tenant_profile_id,recipient_user_id) >= 1'])
table('notification_attempts','12_operations','Immutable delivery attempts/provider receipts; retries are observable.', '''
notification_id|uuid|@notifications
attempt|integer|CHECK:attempt > 0
provider_reference|text|?
status|text|CHECK:status IN ('sent','delivered','failed')
error_code|text|?
attempted_at|timestamptz
''',org=True,immutable=True,uniques=[('organization_id','notification_id','attempt')])
table('organization_audit_logs','12_operations','Append-only redacted activity envelope; entity IDs may refer to archived subjects.', '''
actor_user_id|uuid|@users|?
support_access_session_id|uuid|@support_access_sessions|?
action|text
subject_type|text
subject_id|uuid|?
request_id|uuid
redacted_context|jsonb|='{}'::jsonb
occurred_at|timestamptz
''',org=True,immutable=True,indexes=[('organization_id','occurred_at')])
table('outbox_events','12_operations','Transactional event envelope; business mutations commit with their downstream work.', '''
organization_id|uuid|@organizations|?
aggregate_type|text
aggregate_id|uuid
event_type|text
event_key|text|UQ
redacted_payload|jsonb
available_at|timestamptz
published_at|timestamptz|?
attempt_count|integer|=0|CHECK:attempt_count >= 0
last_error_code|text|?
''')
table('idempotency_keys','12_operations','API duplicate guard is scoped by workspace, actor and endpoint.', '''
actor_user_id|uuid|@users
operation|text
idempotency_key|text
request_sha256|char(64)
status|text|CHECK:status IN ('processing','completed','failed')
response_document_id|uuid|@documents|?
expires_at|timestamptz
''',org=True,uniques=[('organization_id','actor_user_id','operation','idempotency_key')])
table('referrals','12_operations','Optional caretaker/block onboarding referrals; no automatic reward entitlement.', '''
referrer_user_id|uuid|@users
referred_organization_id|uuid|@organizations|UQ
campaign_code|text
status|text|CHECK:status IN ('submitted','verified','qualified','rejected')
qualified_at|timestamptz|?
''')
table('referral_rewards','12_operations','Approved reward accounting separate from tenant money.', '''
referral_id|uuid|@referrals
amount_minor|bigint|CHECK:amount_minor >= 0
approved_by_admin_id|uuid|@platform_admins|?
status|text|CHECK:status IN ('proposed','approved','paid','cancelled')
payment_reference|text|?
paid_at|timestamptz|?
''',money=True)

table('document_access_grants','11_reports','Private evidence disclosure grants; a file FK alone never authorizes reading its bytes.', '''
document_id|uuid|@documents
grantee_user_id|uuid|@users|?
tenant_consent_id|uuid|@tenant_consents|?
purpose|text
expires_at|timestamptz
revoked_at|timestamptz|?
''',checks=['num_nonnulls(grantee_user_id,report_recipient_id) = 1'])

from schema_revision import apply_revision
apply_revision(TABLES, table, Column)

def reference_columns(source: Table, column: Column):
    """Composite keys enforce workspace AND currency boundaries at the database layer."""
    parts=column.ref.split('.')
    target=TABLES[parts[0]]
    target_key=parts[1] if len(parts)>1 else 'id'
    local=[column.name]; remote=[target_key]
    source_names={c.name for c in source.columns}
    if target.org and 'organization_id' in source_names and column.name != 'organization_id':
        local.insert(0,'organization_id');remote.insert(0,'organization_id')
    if column.same_currency:
        assert target.money and source.money,(source.name,column.name)
        local.append('currency_code');remote.append('currency_code')
    return target,tuple(local),tuple(remote)

def reference_is_unique(source: Table, local_columns):
    keys=list(source.uniques)+[(c.name,) for c in source.columns if c.unique or c.pk]
    return any(set(k).issubset(local_columns) for k in keys)

def validate_model():
    for t in TABLES.values():
        names=[c.name for c in t.columns]
        assert len(names)==len(set(names)),t.name
        assert any(c.pk for c in t.columns),t.name
        for uq in t.uniques:assert set(uq)<=set(names),(t.name,uq)
        for c in t.columns:
            if not c.ref:continue
            target,local,remote=reference_columns(t,c)
            target_names={x.name for x in target.columns}
            assert set(remote)<=target_names,(t.name,c.name,remote)
            key=tuple(x.name for x in target.columns if x.pk)
            assert remote==key or remote in target.uniques or (len(remote)==1 and next(x for x in target.columns if x.name==remote[0]).unique),(t.name,c.name,remote)
    return len(TABLES),sum(len(t.columns) for t in TABLES.values())

if __name__=='__main__':print(validate_model())
