"""Rollback-only R3 authorization, authority and privacy cases."""
def additional_tests(base_cases):
 from validate_database import ins,uid,assert_sql,cycle_source
 cases=[]
 def add(name,sql,error=None):cases.append((name,sql,error))
 def role(code,permissions,user='user1',scope='assigned_properties',owner=None):
  s=ins('organization_roles',id=uid(code),code=code,name=code)
  for p in permissions:s+=f"INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT '{uid('org1')}','{uid(code)}',id FROM permissions WHERE code='{p}';\n"
  kwargs={'property_owner_id':uid(owner)} if owner else {}
  return s+ins('membership_roles',id=uid(code+'assignment'),membership_id=uid('member1'),organization_role_id=uid(code),access_scope=scope,**kwargs)
 def check_sql(code,cap='properties.view',prop='property1'):
  return f"SELECT rw_can_property('{uid('user1')}','{uid('org1')}','{uid(prop)}','{cap}')"
 # Remove broad owner assignment in fixtures for staff role tests.
 narrow=f"UPDATE membership_roles SET revoked_at=CURRENT_TIMESTAMP WHERE id='{uid('owner-assignment1')}';\n"
 prop=ins('properties',id=uid('other-property'),name='Other property same workspace',country_code='KE',timezone='Africa/Nairobi',address={},management_started_on='2026-01-01')
 caretaker=narrow+prop+role('caretaker',['properties.view','maintenance.manage'])+ins('property_access_grants',property_id=uid('property1'),membership_role_id=uid('caretakerassignment'),granted_by_membership_id=uid('member1'))
 add('caretaker sees only explicitly assigned property',caretaker+assert_sql(check_sql('caretaker'))+assert_sql(check_sql('caretaker',prop='other-property').replace('SELECT rw_can','SELECT NOT rw_can')))
 add('caretaker cannot read rent payments',caretaker+assert_sql(check_sql('caretaker','payments.view').replace('SELECT rw_can','SELECT NOT rw_can')))
 add('caretaker cannot be assigned all properties',narrow+role('caretaker',['properties.view'],scope='all_properties'),'23514')
 add('cross-organization property grant rejected',role('accountant',['payments.view'])+ins('property_access_grants',property_id=uid('property2'),membership_role_id=uid('accountantassignment'),granted_by_membership_id=uid('member1')),'23503')
 add('workspace roles cannot acquire platform review capabilities',f"INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT '{uid('org1')}','{uid('owner-role1')}',id FROM permissions WHERE code='verification.review';",'23514')
 session=f"SELECT set_config('app.organization_id','{uid('org1')}',true); SELECT set_config('app.user_id','{uid('user1')}',true); SET LOCAL ROLE rw_rental_app;"
 add('property RLS hides unassigned buildings from caretaker',caretaker+session+assert_sql('SELECT COUNT(*)=1 FROM properties'))
 add('caretaker cannot escalate their own team role',caretaker+session+ins('organization_roles',code='unauthorized',name='Unauthorized'),'42501')
 add('revoked staff assignment removes access immediately',caretaker+f"UPDATE membership_roles SET revoked_at=CURRENT_TIMESTAMP WHERE id='{uid('caretakerassignment')}';"+assert_sql(check_sql('caretaker').replace('SELECT rw_can','SELECT NOT rw_can')))
 owner=narrow+prop+ins('property_owners',id=uid('owner-party'),display_name='Synthetic represented owner',kind='person')
 owner+=ins('property_owner_memberships',property_owner_id=uid('owner-party'),membership_id=uid('member1'),verified_by_membership_id=uid('member1'))
 owner+=ins('property_ownerships',property_id=uid('property1'),property_owner_id=uid('owner-party'),share_basis_points=10000,starts_on='2020-01-01')
 owner+=role('property_owner_viewer',['properties.view','statements.view'],scope='owned_properties',owner='owner-party')
 add('agency owner sees their own building only',owner+assert_sql(check_sql('owner'))+assert_sql(check_sql('owner',prop='other-property').replace('SELECT rw_can','SELECT NOT rw_can')))
 add('owner viewer cannot obtain unrestricted scope',narrow+role('property_owner_viewer',['properties.view'],scope='all_properties'),'23514')
 # Neither property cache flags nor workspace cache flags satisfy review gates.
 add('workspace record alone does not prove property authority',assert_sql(f"SELECT NOT rw_property_authorized('{uid('org1')}','{uid('property1')}')"))
 add('tenant invitation blocked without independent authority review',ins('lease_invitations',lease_id=uid('lease1'),tenant_profile_id=uid('tenant1'),token_hash='a'*64,expires_at='2099-01-01'),'23514')
 block=ins('collection_blocks',property_id=uid('property1'),reason_code='provider_outage',reason='Synthetic platform outage',starts_at='2026-12-01T00:00:00Z',ends_at='2027-01-01T00:00:00Z',recorded_by_user_id=uid('user1'))
 add('platform collection blocks cannot create a negative score month',block+cycle_source(),'23514')
 add('an excluded month has no outcome or score award',block+ins('credit_cycles',credit_account_id=uid('credit1'),score_policy_version_id='00000000-0000-4000-8000-000000000100',period_start='2026-12-01',period_end='2027-01-01',revision=1,status='excluded',facts_as_of='2027-01-02',verified_month=False,exclusion_reason='Provider outage'))
 app=f"SELECT set_config('app.user_id','{uid('user1')}',true);"+ins('verification_applications',id=uid('application'),applicant_user_id=uid('user1'),kind='property_authority',property_id=uid('property1'),country_code='KE',applicant_capacity='individual_owner')
 revision=ins('verification_evidence_revisions',id=uid('revision'),verification_application_id=uid('application'),version=1,submitted_by_user_id=uid('user1'),submitted_at='2026-12-01',payload_digest='a'*64,applicant_snapshot={})
 add('evidence versions cannot skip sequence numbers',app+revision.replace(', 1,',', 3,',1),'23514')
 add('submitted evidence is immutable',app+revision+f"UPDATE verification_evidence_revisions SET payload_digest='{'b'*64}' WHERE id='{uid('revision')}';",'23514')
 add('submit requires actual versioned evidence documents',app+revision+f"SELECT set_config('app.user_id','{uid('user1')}',true);UPDATE verification_applications SET current_revision_id='{uid('revision')}',status='submitted' WHERE id='{uid('application')}';",'23514')
 # Platform administrator does not automatically receive credit facts.
 admin=ins('platform_admins',id=uid('admin1'),user_id=uid('user1'))
 admin+=f"INSERT INTO platform_admin_role_assignments(platform_admin_id,platform_role_id) SELECT '{uid('admin1')}',id FROM platform_roles WHERE code='super_admin';"
 add('super admin has no automatic private score permission',admin+assert_sql(f"SELECT NOT rw_has_platform_permission('{uid('user1')}','credit.case.read')"))
 add('ownership reviewer role does not authorize personal score reads',admin+assert_sql(f"SELECT rw_has_platform_permission('{uid('user1')}','verification.review')")+assert_sql(f"SELECT NOT rw_can_review_credit('{uid('user1')}','{uid('credit1')}','{uid('no-grant')}','score_facts')"))
 add('rental DB role cannot read tenant score snapshots',session+'SELECT * FROM score_snapshots;','42501')
 add('platform DB role cannot read tenant score snapshots',"SET LOCAL ROLE rw_platform_service; SELECT * FROM score_snapshots;",'42501')
 # Self-review rejection is checked before evidence status, preventing applicant-admin bypass.
 add('applicant cannot independently review their own property',app+revision+admin+f"SELECT set_config('app.user_id','{uid('user1')}',true);"+ins('verification_checks',verification_application_id=uid('application'),revision_id=uid('revision'),check_type='property_ownership',result='passed',method='Synthetic independent search',performed_by_admin_id=uid('admin1'),performed_at='2026-12-01'),'23514')
 def authority():
  sql=ins('platform_admins',id=uid('admin2'),user_id=uid('user2'))
  sql+=f"INSERT INTO platform_admin_role_assignments(platform_admin_id,platform_role_id) SELECT '{uid('admin2')}',id FROM platform_roles WHERE code='ownership_verifier';"
  sql+=ins('documents',id=uid('authority-doc'),organization_id=uid('org1'),uploaded_by_user_id=uid('user1'),storage_key='private/synthetic-authority',sha256='a'*64,mime_type='application/pdf',document_type='synthetic_authority',encryption_key_ref='test/key')
  for suffix,kind,check_type in [('identity','applicant_identity','identity'),('property','property_authority','property_ownership')]:
   appid=uid('approved-'+suffix);revisionid=uid('approved-revision-'+suffix)
   sql+=f"SELECT set_config('app.user_id','{uid('user1')}',true);"+ins('verification_applications',id=appid,applicant_user_id=uid('user1'),kind=kind,property_id=uid('property1') if suffix=='property' else None,country_code='KE',applicant_capacity='individual_owner')
   sql+=ins('verification_evidence_revisions',id=revisionid,verification_application_id=appid,version=1,submitted_by_user_id=uid('user1'),submitted_at='2026-12-01',payload_digest='a'*64,applicant_snapshot={})
   sql+=ins('verification_evidence_documents',verification_application_id=appid,revision_id=revisionid,document_id=uid('authority-doc'),evidence_kind='identity' if suffix=='identity' else 'ownership')
   sql+=f"SELECT set_config('app.user_id','{uid('user1')}',true);UPDATE verification_applications SET current_revision_id='{revisionid}',status='submitted' WHERE id='{appid}';SELECT set_config('app.user_id','{uid('user2')}',true);UPDATE verification_applications SET status='under_review',last_reason='Independent review started' WHERE id='{appid}';"
   sql+=ins('verification_checks',verification_application_id=appid,revision_id=revisionid,check_type=check_type,result='passed',method='Synthetic independent source',performed_by_admin_id=uid('admin2'),performed_at='2026-12-02')
   sql+=ins('verification_decisions',verification_application_id=appid,revision_id=revisionid,reviewer_admin_id=uid('admin2'),outcome='approved',reason='Synthetic checks completed',decided_at='2026-12-02',expires_at='2099-01-01')
   sql+=f"UPDATE verification_applications SET status='approved',last_reason='Synthetic checks completed' WHERE id='{appid}';"
  return sql
 approved=authority()
 add('independent identity and property approvals enable only the reviewed building',approved+assert_sql(f"SELECT rw_property_authorized('{uid('org1')}','{uid('property1')}')")+prop+assert_sql(f"SELECT NOT rw_property_authorized('{uid('org1')}','{uid('other-property')}')"))
 add('approved property allows an invitation without requiring another registration wizard',approved+ins('lease_invitations',lease_id=uid('lease1'),tenant_profile_id=uid('tenant1'),token_hash='a'*64,expires_at='2099-01-01'))
 revoke=ins('verification_decisions',verification_application_id=uid('approved-property'),revision_id=uid('approved-revision-property'),reviewer_admin_id=uid('admin2'),outcome='revoked',reason='Authority withdrawn',decided_at='2026-12-03')+f"UPDATE verification_applications SET status='revoked',last_reason='Authority withdrawn' WHERE id='{uid('approved-property')}';"
 add('authority revocation disables a property immediately',approved+revoke+assert_sql(f"SELECT NOT rw_property_authorized('{uid('org1')}','{uid('property1')}')"))
 add('revoked authority preserves historic rent receipts and evidence',approved+revoke+assert_sql(f"SELECT COUNT(*)=1 FROM payments WHERE id='{uid('pay1')}'"))
 add('review transitions append immutable actor and evidence history',approved+assert_sql(f"SELECT COUNT(*)=8 FROM verification_application_events WHERE verification_application_id IN ('{uid('approved-identity')}','{uid('approved-property')}')"))
 share=next(sql for name,sql,error in base_cases if name=='valid consent allows current report grant')
 add('one tenant cannot consent to share another tenant report',share.replace(uid('user1'),uid('user2')),'23514')
 add('report share cannot swap recipient after consent',share+ins('report_recipients',id=uid('recipient2'),tenant_identity_id=uid('identity1'),display_name='Different recipient')+f"UPDATE report_share_grants SET report_recipient_id='{uid('recipient2')}' WHERE id='{uid('grant')}';",'23514')
 add('consent scope cannot silently expand',share+f"UPDATE tenant_consents SET data_scope='{{\"score\":true,\"identity\":true}}' WHERE id='{uid('consent')}';",'23514')
 import datetime
 start=datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(minutes=1);end=start+datetime.timedelta(days=1)
 case=admin+ins('platform_admins',id=uid('admin2'),user_id=uid('user2'))
 for who,which in [('admin1','credit_reviewer'),('admin2','privacy_officer')]:case+=f"INSERT INTO platform_admin_role_assignments(platform_admin_id,platform_role_id) SELECT '{uid(who)}',id FROM platform_roles WHERE code='{which}';"
 case+=ins('credit_disputes',id=uid('dispute'),credit_account_id=uid('credit1'),opened_by_user_id=uid('user1'),reason='Synthetic dispute',status='open')
 case+=ins('credit_review_cases',id=uid('case'),credit_account_id=uid('credit1'),credit_dispute_id=uid('dispute'),purpose='Resolve disputed rent evidence',opened_by_user_id=uid('user1'),opened_at=start.isoformat())
 grant=ins('credit_review_access_grants',id=uid('case-grant'),credit_review_case_id=uid('case'),credit_account_id=uid('credit1'),reviewer_admin_id=uid('admin1'),approved_by_admin_id=uid('admin2'),allowed_scopes='{score_facts}',purpose='Resolve disputed evidence',starts_at=start.isoformat(),expires_at=end.isoformat())
 case+=f"SELECT set_config('app.user_id','{uid('user2')}',true);"+grant
 allowed=f"SELECT rw_can_review_credit('{uid('user1')}','{uid('credit1')}','{uid('case-grant')}','score_facts')"
 add('designated reviewer can read only an independently approved case',case+assert_sql(allowed))
 add('case grant does not expose another tenant account',case+assert_sql(allowed.replace(uid('credit1'),uid('credit2')).replace('SELECT rw_can','SELECT NOT rw_can')))
 add('case grant does not exceed approved data scopes',case+assert_sql(allowed.replace('score_facts','rent_evidence').replace('SELECT rw_can','SELECT NOT rw_can')))
 add('revoked case grant removes score access',case+f"UPDATE credit_review_access_grants SET revoked_at=CURRENT_TIMESTAMP WHERE id='{uid('case-grant')}';"+assert_sql(allowed.replace('SELECT rw_can','SELECT NOT rw_can')))
 add('closed case removes score access',case+f"UPDATE credit_review_cases SET status='closed',closed_at=CURRENT_TIMESTAMP WHERE id='{uid('case')}';"+assert_sql(allowed.replace('SELECT rw_can','SELECT NOT rw_can')))
 payout=ins('payout_accounts',id=uid('payout'),provider_account_id=uid('provider1'),destination_type='bank',account_token_ciphertext='synthetic-encrypted-destination',display_last_four='1234',status='verified',verified_at='2026-12-01')
 payout+=ins('payout_account_verifications',payout_account_id=uid('payout'),reviewed_by_admin_id=uid('admin2'),beneficiary_digest='a'*64,provider_reference='SYNTHETIC-PAYOUT-CHECK',status='verified',verified_at='2026-12-01',expires_at='2099-01-01')
 payout+=ins('property_payout_routes',id=uid('route'),property_id=uid('property1'),payout_account_id=uid('payout'),share_basis_points=10000,starts_on='2026-01-01',approved_by_membership_id=uid('member1'))
 capability=f"SELECT id FROM market_payment_capabilities WHERE country_code='KE' AND currency_code='KES' AND channel='mpesa'"
 intent=ins('payment_intents',id=uid('intent'),provider_account_id=uid('provider1'),tenant_profile_id=uid('tenant1'),invoice_id=uid('invoice1'),property_id=uid('property1'),market_payment_capability_id='CAPABILITY_PLACEHOLDER',payout_route_id=uid('route'),amount_minor=1000000,idempotency_key='SYNTHETIC-INTENT',channel='mpesa',status='initiated')
 intent=intent.replace("'CAPABILITY_PLACEHOLDER'",'('+capability+')')
 ready=approved+payout+"UPDATE market_payment_capabilities SET status='approved' WHERE country_code='KE' AND currency_code='KES' AND channel='mpesa';"
 target=ins('payment_intent_targets',payment_intent_id=uid('intent'),payment_obligation_id=uid('ob1'),amount_minor=1000000)
 add('approved property merchant channel and payout can initiate a rent portion',ready+intent+target)
 add('payment intentions and targets do not reduce rent balances',ready+intent+target+assert_sql(f"SELECT balance_minor=3500000 FROM v_obligation_balances WHERE obligation_id='{uid('ob1')}'"))
 add('test-only payment market cannot initiate live collection',approved+payout+intent,'23514')
 add('portion targets cannot exceed the intended amount',ready+intent+target.replace('1000000','1000001'),'23514')
 add('administrative block prevents new checkout intents',ready+block+intent,'23514')
 add('verified payout destination changes require a new account verification',approved+payout+f"UPDATE payout_accounts SET account_token_ciphertext='changed-destination' WHERE id='{uid('payout')}';",'23514')
 add('closed score cycles cannot be inserted without source evidence',ins('credit_cycles',credit_account_id=uid('credit1'),score_policy_version_id='00000000-0000-4000-8000-000000000100',period_start='2026-12-01',period_end='2027-01-01',revision=1,status='final',facts_as_of='2027-01-01',verified_month=True),'23514')
 bootstrap=f"SELECT set_config('app.user_id','{uid('user1')}',true);SELECT rw_bootstrap_workspace_roles('{uid('org1')}','{uid('user1')}');SELECT rw_bootstrap_workspace_roles('{uid('org1')}','{uid('user1')}');"
 add('workspace role bootstrap is scoped and repeatable',bootstrap+assert_sql(f"SELECT COUNT(*)=6 FROM organization_roles WHERE organization_id='{uid('org1')}'"))
 add('workspace creator cannot bootstrap another landlord roles',f"SELECT set_config('app.user_id','{uid('user1')}',true);SELECT rw_bootstrap_workspace_roles('{uid('org2')}','{uid('user1')}');",'42501')
 add('private report artifact cannot belong to another tenant',share.replace(uid('identity1'),uid('identity2'),1),'23514')
 add('consent expiry must follow the recorded consent',share+ins('tenant_consents',tenant_identity_id=uid('identity1'),report_recipient_id=uid('recipient'),purpose='report_sharing',notice_version='synthetic',data_scope={'score':True},granted_by_user_id=uid('user1'),granted_at='2026-12-01',expires_at='2026-11-01'),'23514')
 portable=ins('tenant_profiles',id=uid('portable-profile'),organization_id=uid('org2'),tenant_identity_id=uid('identity1'),customer_number='PORTABLE',display_name='Same tenant in a second workspace',status='active',identity_link_verified_at='2026-01-01')
 portable+=ins('leases',id=uid('portable-lease'),organization_id=uid('org2'),property_id=uid('property2'),lease_number='PORTABLE-LEASE',status='active',starts_on='2026-11-01')
 portable+=ins('lease_parties',organization_id=uid('org2'),lease_id=uid('portable-lease'),tenant_profile_id=uid('portable-profile'),party_role='primary_tenant',rent_share_basis_points=10000,starts_on='2026-11-01')
 portable+=ins('collection_blocks',organization_id=uid('org2'),property_id=uid('property2'),reason_code='provider_outage',reason='Other workspace outage',starts_at='2026-12-01',ends_at='2027-01-01',recorded_by_user_id=uid('user2'))
 portable+=f"SELECT set_config('app.organization_id','{uid('org1')}',true);SELECT set_config('app.user_id','{uid('user1')}',true);SET LOCAL ROLE rw_credit_service;"
 add('private scoring sees administrative blocks in the tenant other workspace',portable+cycle_source(),'23514')
 return cases
