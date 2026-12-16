"""R3: scoped teams, property authority, private rent reports; no lending module."""
def apply_revision(tables,table,Column):
 def drop(name,*cols):tables[name].columns[:]=[c for c in tables[name].columns if c.name not in cols]
 def add(name,spec):
  temp='revision_columns';obj=table(temp,tables[name].module,'temporary',spec,pk=False)
  tables[name].columns[-1:-1]=[c for c in obj.columns if c.name not in ('created_at','updated_at')];del tables[temp]
 def check(name,col,value):next(c for c in tables[name].columns if c.name==col).check=value
 drop('organizations','verification_status')
 drop('properties','verification_status')
 drop('property_owners','portal_membership_id')
 add('permissions',"domain|text|='workspace'|CHECK:domain IN ('workspace','platform')")
 add('organization_roles',"is_system_template|boolean|=false")
 add('platform_admin_role_assignments',"starts_at|timestamptz|=CURRENT_TIMESTAMP\nexpires_at|timestamptz|?\nrevoked_at|timestamptz|?")
 add('membership_roles',"access_scope|text|='assigned_properties'|CHECK:access_scope IN ('all_properties','assigned_properties','owned_properties')\nproperty_owner_id|uuid|@property_owners|?\nstarts_at|timestamptz|=CURRENT_TIMESTAMP\nexpires_at|timestamptz|?\nrevoked_at|timestamptz|?\ngranted_by_membership_id|uuid|@organization_memberships|?")
 tables['membership_roles'].checks+=['expires_at IS NULL OR expires_at > starts_at',"(access_scope='owned_properties')=(property_owner_id IS NOT NULL)"]
 tables['membership_roles'].uniques=[('organization_id','id')]
 drop('property_access_grants','membership_id','capability')
 add('property_access_grants',"membership_role_id|uuid|@membership_roles\nstarts_at|timestamptz|=CURRENT_TIMESTAMP\nexpires_at|timestamptz|?")
 tables['property_access_grants'].uniques=[('organization_id','id'),('organization_id','property_id','membership_role_id')]
 tables['property_access_grants'].checks+=['expires_at IS NULL OR expires_at > starts_at']
 add('organization_invitations',"access_scope|text|='assigned_properties'|CHECK:access_scope IN ('all_properties','assigned_properties','owned_properties')\nproperty_owner_id|uuid|@property_owners|?")
 tables['organization_invitations'].checks += ["(access_scope='owned_properties')=(property_owner_id IS NOT NULL)"]
 add('leases',"property_id|uuid|@properties|CC")
 add('payment_intents',"property_id|uuid|@properties|CC\nmarket_payment_capability_id|uuid|@market_payment_capabilities\npayout_route_id|uuid|@property_payout_routes|CC\nretry_of_intent_id|uuid|@payment_intents|?|CC")
 tables['payment_intents'].checks+=['retry_of_intent_id IS NULL OR retry_of_intent_id <> id']
 add('credit_cycles',"exclusion_reason|text|?")
 check('credit_cycles','status',"status IN ('provisional','final','excluded')")
 tables['credit_cycles'].checks+=["status <> 'excluded' OR (exclusion_reason IS NOT NULL AND NOT verified_month AND outcome_rule_id IS NULL)"]
 # Remove partner-specific recipient identity; sharing works without a lender account.
 drop('tenant_consents','recipient_type','grantee_organization_id')
 tables['tenant_consents'].checks=['expires_at IS NULL OR expires_at > granted_at']
 check('tenant_consents','purpose',"purpose IN ('report_sharing','rental_screening','credit_assessment')")
 add('tenant_consents',"report_recipient_id|uuid|@report_recipients")
 add('report_share_grants',"report_recipient_id|uuid|@report_recipients")
 add('report_access_logs',"report_recipient_id|uuid|@report_recipients|?\nip_fingerprint_hash|char(64)|?")
 tables['document_access_grants'].checks=[]
 add('document_access_grants',"report_recipient_id|uuid|@report_recipients|?\nverification_application_id|uuid|@verification_applications|?")
 tables['document_access_grants'].checks += ['num_nonnulls(grantee_user_id,report_recipient_id)=1']
 table('platform_role_permissions','02_platform','Internal platform capabilities, separate from workspace role assignment.', '''
platform_role_id|uuid|@platform_roles
permission_id|uuid|@permissions
''',uniques=[('platform_role_id','permission_id')])
 table('property_owner_memberships','05_properties','Verified owner representatives within an agency workspace; ownership alone is not login permission.', '''
property_owner_id|uuid|@property_owners
membership_id|uuid|@organization_memberships
starts_at|timestamptz|=CURRENT_TIMESTAMP
expires_at|timestamptz|?
revoked_at|timestamptz|?
verified_by_membership_id|uuid|@organization_memberships
''',org=True,uniques=[('organization_id','property_owner_id','membership_id')],checks=['expires_at IS NULL OR expires_at > starts_at'])
 table('organization_invitation_properties','03_workspaces','Pending staff invitation property scope copied only after authenticated, single-use acceptance.', '''
organization_invitation_id|uuid|@organization_invitations
property_id|uuid|@properties
''',org=True,uniques=[('organization_id','organization_invitation_id','property_id')])
 table('management_agreements','05_properties','Owner authorisation to manage a particular property, with effective dates and authority evidence.', '''
property_id|uuid|@properties
property_owner_id|uuid|@property_owners
agreement_reference|text
mandate_document_id|uuid|@documents
starts_on|date
ends_on|date|?
status|text|='draft'|CHECK:status IN ('draft','submitted','active','expired','revoked','ended')
verified_by_admin_id|uuid|@platform_admins|?
verified_at|timestamptz|?
revoked_at|timestamptz|?
''',org=True,uniques=[('organization_id','agreement_reference')],checks=['ends_on IS NULL OR ends_on > starts_on'])
 table('management_agreement_events','05_properties','Immutable authority and expiry/revocation history; no rewrites of historic owner statements.', '''
management_agreement_id|uuid|@management_agreements
event_type|text
actor_user_id|uuid|@users
reason|text
occurred_at|timestamptz
''',org=True,immutable=True)
 table('verification_applications','03_workspaces','Draft applicant case. Identity approval and property authority are separate applications; no automatic portfolio approval.', '''
applicant_user_id|uuid|@users
kind|text|CHECK:kind IN ('applicant_identity','property_authority')
property_id|uuid|@properties|?
management_agreement_id|uuid|@management_agreements|?
country_code|char(2)|@countries.code
applicant_capacity|text|CHECK:applicant_capacity IN ('individual_owner','company_representative','authorized_manager')
status|text|='draft'|CHECK:status IN ('draft','submitted','under_review','needs_information','approved','rejected','withdrawn','expired','revoked')
current_revision_id|uuid|@verification_evidence_revisions|?
submitted_at|timestamptz|?
assigned_reviewer_admin_id|uuid|@platform_admins|?
last_reason|text|?
''',org=True,checks=["(kind='property_authority')=(property_id IS NOT NULL)","applicant_capacity <> 'authorized_manager' OR kind <> 'property_authority' OR management_agreement_id IS NOT NULL"])
 table('verification_evidence_revisions','03_workspaces','Immutable submitted evidence version. New information creates a new revision; source documents are never replaced.', '''
verification_application_id|uuid|@verification_applications
version|integer|CHECK:version > 0
submitted_by_user_id|uuid|@users
submitted_at|timestamptz
payload_digest|char(64)
applicant_snapshot|jsonb
property_reference_ciphertext|text|?
''',org=True,immutable=True,uniques=[('organization_id','verification_application_id','version'),('organization_id','verification_application_id','id')])
 table('verification_evidence_documents','03_workspaces','Private document links bound to an immutable evidence revision and declared evidence purpose.', '''
verification_application_id|uuid|@verification_applications
revision_id|uuid|@verification_evidence_revisions
document_id|uuid|@documents
evidence_kind|text|CHECK:evidence_kind IN ('identity','company_representation','ownership','management_mandate','independent_search','other')
''',org=True,immutable=True,uniques=[('organization_id','revision_id','document_id')])
 table('verification_checks','03_workspaces','Independent reviewer checks with provenance. Uploaded deeds alone do not establish authority.', '''
verification_application_id|uuid|@verification_applications
revision_id|uuid|@verification_evidence_revisions
check_type|text|CHECK:check_type IN ('identity','company_representation','property_ownership','management_authority')
result|text|CHECK:result IN ('passed','failed','inconclusive')
method|text
source_reference_ciphertext|text|?
evidence_document_id|uuid|@documents|?
performed_by_admin_id|uuid|@platform_admins
performed_at|timestamptz
''',org=True,immutable=True)
 table('verification_decisions','03_workspaces','Immutable, reasoned decisions for one revision. Approval expiry and later revocation are explicit.', '''
verification_application_id|uuid|@verification_applications
revision_id|uuid|@verification_evidence_revisions
reviewer_admin_id|uuid|@platform_admins
outcome|text|CHECK:outcome IN ('approved','needs_information','rejected','revoked','expired')
reason|text|CHECK:length(btrim(reason)) > 0
decided_at|timestamptz
expires_at|timestamptz|?
''',org=True,immutable=True,checks=["outcome <> 'approved' OR (expires_at IS NOT NULL AND expires_at > decided_at)"])
 table('verification_application_events','03_workspaces','Append-only application state transitions, actors and evidence versions, inserted by database transition guard.', '''
verification_application_id|uuid|@verification_applications
revision_id|uuid|@verification_evidence_revisions|?
from_status|text|?
to_status|text
actor_user_id|uuid|@users
reason|text
occurred_at|timestamptz
''',org=True,immutable=True)
 table('payout_account_verifications','08_payments','Independent payout-beneficiary checks; a change creates a new account/version requiring re-verification.', '''
payout_account_id|uuid|@payout_accounts
reviewed_by_admin_id|uuid|@platform_admins
beneficiary_digest|char(64)
provider_reference|text
status|text|CHECK:status IN ('verified','rejected','revoked')
verified_at|timestamptz
expires_at|timestamptz
''',org=True,immutable=True,checks=['expires_at > verified_at'])
 table('collection_blocks','08_payments','Administrative/provider collection pauses. Preserve receipts and prevent tenant score penalties in overlapping periods.', '''
property_id|uuid|@properties
reason_code|text|CHECK:reason_code IN ('verification_pending','verification_revoked','merchant_restricted','payout_changed','provider_outage','platform_error')
reason|text
starts_at|timestamptz
ends_at|timestamptz|?
recorded_by_user_id|uuid|@users
source_verification_application_id|uuid|@verification_applications|?
''',org=True,checks=['ends_at IS NULL OR ends_at > starts_at'])
 table('credit_cycle_exclusions','10_credit','Immutable links from a score month to administrative payment blocks; excluded months produce no reward or penalty.', '''
credit_cycle_id|uuid|@credit_cycles
collection_block_id|uuid|@collection_blocks
reason|text
''',org=True,immutable=True,uniques=[('organization_id','credit_cycle_id','collection_block_id')])
 table('report_recipients','11_reports','Tenant-selected external report recipients; no lender account, products or underwriting records.', '''
tenant_identity_id|uuid|@tenant_identities
display_name|text
contact_ciphertext|text|?
contact_hash|char(64)|?
verified_user_id|uuid|@users|?
verified_at|timestamptz|?
''')
 table('credit_review_cases','11_reports','Purpose-limited dispute or fraud review of one tenant account. General administration is insufficient.', '''
credit_account_id|uuid|@credit_accounts
credit_dispute_id|uuid|@credit_disputes|?
credit_risk_flag_id|uuid|@credit_risk_flags|?
purpose|text
status|text|='open'|CHECK:status IN ('open','under_review','resolved','closed')
opened_by_user_id|uuid|@users
opened_at|timestamptz
closed_at|timestamptz|?
''',checks=['num_nonnulls(credit_dispute_id,credit_risk_flag_id)=1'])
 table('credit_review_access_grants','11_reports','Named credit reviewer, case, subject, minimal scopes, independent approval and expiry; not a super admin wildcard.', '''
credit_review_case_id|uuid|@credit_review_cases
credit_account_id|uuid|@credit_accounts
reviewer_admin_id|uuid|@platform_admins
approved_by_admin_id|uuid|@platform_admins
allowed_scopes|text[]
purpose|text
starts_at|timestamptz
expires_at|timestamptz
revoked_at|timestamptz|?
''',checks=['expires_at > starts_at','reviewer_admin_id <> approved_by_admin_id',"allowed_scopes <@ ARRAY['score_facts','rent_evidence']::text[] AND cardinality(allowed_scopes)>0"])
 table('credit_review_access_logs','11_reports','Immutable allowed/denied case access audit without copying personal score values into generic logs.', '''
credit_review_access_grant_id|uuid|@credit_review_access_grants
actor_admin_id|uuid|@platform_admins
credit_account_id|uuid|@credit_accounts
requested_scope|text
outcome|text|CHECK:outcome IN ('allowed','denied')
request_id|uuid
accessed_at|timestamptz
''',immutable=True)
 table('payment_intent_targets','08_payments','Exact requested portion targets; intentions are not cash and never reduce balances before verified allocation.', '''
payment_intent_id|uuid|@payment_intents|CC
payment_obligation_id|uuid|@payment_obligations|CC
amount_minor|bigint|CHECK:amount_minor > 0
''',org=True,money=True,immutable=True,uniques=[('organization_id','payment_intent_id','payment_obligation_id')])
 # Keep deterministic module order in full ERD and Laravel create migrations.
 order=list(dict.fromkeys(t.module for t in tables.values()))
 sorted_tables=sorted(tables.items(),key=lambda item:order.index(item[1].module))
 tables.clear();tables.update(sorted_tables)
