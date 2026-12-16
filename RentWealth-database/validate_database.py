"""Rollback-only integration checks against an explicitly selected SCRATCH database.

Run with the isolated Unix socket from README. Never point this at production.
Every case creates a deterministic synthetic fixture inside BEGIN/ROLLBACK.
"""
from pathlib import Path
from uuid import uuid5,NAMESPACE_URL
import argparse,json,subprocess,datetime
from model import TABLES

OUT=Path(__file__).parent
def uid(name):return str(uuid5(NAMESPACE_URL,'rentwealth-design-test:'+name))
def val(v):
    if v is None:return 'NULL'
    if isinstance(v,bool):return 'true' if v else 'false'
    if isinstance(v,(int,float)):return str(v)
    if isinstance(v,(list,dict)):v=json.dumps(v)
    return "'"+str(v).replace("'","''")+"'"
def ins(t,**kw):
    model=TABLES[t]
    if model.org:kw.setdefault('organization_id',uid('org1'))
    if model.money:kw.setdefault('currency_code','KES')
    return f'INSERT INTO {t} ('+', '.join(kw)+') VALUES ('+', '.join(val(v) for v in kw.values())+');\n'
def assert_sql(q,msg='assertion failed'):
    return f'SELECT pg_temp.rw_assert(({q}),{val(msg)});\n'
def allocation(name,amount=1000000,**kw):
    d=dict(id=uid(name),payment_id=uid('pay1'),payment_obligation_id=uid('ob1'),entry_type='apply',amount_minor=amount,
           allocation_key=name,effective_at='2026-12-01T10:00:00Z');d.update(kw)
    return ins('payment_allocations',**d)
def journal(name,bad=False):
    j=uid(name)
    return (ins('journal_entries',id=j,business_key=name,entry_kind='opening',status='draft',effective_at='2026-12-01T10:00:00Z',description='Test journal')
        +ins('journal_postings',journal_entry_id=j,ledger_account_id=uid('asset'),side='debit',amount_minor=100,line_number=1)
        +ins('journal_postings',journal_entry_id=j,ledger_account_id=uid('liability'),side='credit',amount_minor=99 if bad else 100,line_number=2)
        +f"UPDATE journal_entries SET status='posted',posted_at=CURRENT_TIMESTAMP WHERE id='{j}';\n")

def fixture():
    s=''
    for n in (1,2):
        s+=ins('users',id=uid('user'+str(n)),email=f'rw-design-{n}@example.test',display_name=f'Synthetic user {n}',status='active')
        s+=ins('organizations',id=uid('org'+str(n)),name=f'Synthetic landlord {n}',kind='individual_landlord',country_code='KE',default_currency_code='KES',timezone='Africa/Nairobi',status='active',owner_user_id=uid('user'+str(n)))
        s+=ins('organization_memberships',id=uid('member'+str(n)),organization_id=uid('org'+str(n)),user_id=uid('user'+str(n)),status='active')
        s+=ins('tenant_identities',id=uid('identity'+str(n)),user_id=uid('user'+str(n)),public_tenant_number='SYNTHETIC-'+str(n),legal_name_ciphertext='not-real-encrypted-personal-data',residency_country_code='KE',verification_status='verified')
        s+=ins('tenant_profiles',id=uid('tenant'+str(n)),organization_id=uid('org'+str(n)),tenant_identity_id=uid('identity'+str(n)),customer_number=str(n),display_name=f'Synthetic tenant {n}',status='active',identity_link_verified_at='2026-01-01T00:00:00Z')
        s+=ins('properties',id=uid('property'+str(n)),organization_id=uid('org'+str(n)),name=f'Test property {n}',country_code='KE',timezone='Africa/Nairobi',address={},management_started_on='2026-01-01')
        s+=ins('unit_types',id=uid('type'+str(n)),organization_id=uid('org'+str(n)),code='1BR',name='One bedroom',bedrooms=1)
    for n in (1,2):
        s+=ins('units',id=uid('unit'+str(n)),property_id=uid('property1'),unit_type_id=uid('type1'),unit_number=str(n),physical_status='ready')
        s+=ins('leases',property_id=uid('property1'),id=uid('lease'+str(n)),lease_number='LEASE-'+str(n),status='active',starts_on='2026-01-01')
        s+=ins('lease_parties',lease_id=uid('lease'+str(n)),tenant_profile_id=uid('tenant1'),party_role='primary_tenant',rent_share_basis_points=10000,starts_on='2026-01-01')
        s+=ins('lease_terms',id=uid('term'+str(n)),lease_id=uid('lease'+str(n)),version=1,valid_from='2026-01-01',monthly_rent_minor=3500000,deposit_required_minor=3500000,due_day=5,grace_days=0,payment_mode='flexible_portions',proration_basis='actual_calendar_days',accepted_at='2025-12-20T00:00:00Z',accepted_by_user_id=uid('user1'))
    s+=ins('unit_assignments',id=uid('assignment1'),lease_id=uid('lease1'),unit_id=uid('unit1'),status='active',starts_on='2026-01-01')
    s+=ins('invoices',id=uid('invoice1'),tenant_profile_id=uid('tenant1'),lease_id=uid('lease1'),unit_assignment_id=uid('assignment1'),lease_term_id=uid('term1'),invoice_number='INV-1',period_start='2026-12-01',period_end='2027-01-01',status='draft',billing_key='2026-12-tenant1')
    s+=ins('invoice_lines',id=uid('line1'),invoice_id=uid('invoice1'),line_number=1,charge_kind='rent',description='Synthetic December rent',subtotal_minor=3500000,tax_minor=0)
    s+=ins('payment_obligations',id=uid('ob1'),invoice_line_id=uid('line1'),tenant_profile_id=uid('tenant1'),due_at='2026-12-05T20:59:59Z',grace_ends_at='2026-12-05T20:59:59Z',amount_minor=3500000,credit_eligible=True,status='active')
    s+=f"UPDATE invoices SET status='issued',issued_at='2026-12-01' WHERE id='{uid('invoice1')}';\n"
    s+=ins('provider_accounts',id=uid('provider1'),provider_id='00000000-0000-4000-8000-000000000001',provider_account_reference='synthetic-merchant',country_code='KE',credentials_secret_ref='test/secret-reference',webhook_secret_ref='test/webhook-reference',status='verified',verified_at='2026-01-01T00:00:00Z')
    s+=ins('payments',id=uid('pay1'),provider_account_id=uid('provider1'),property_id=uid('property1'),tenant_profile_id=uid('tenant1'),provider_reference='SYNTHETIC-PAY-1',amount_minor=1000000,status='confirmed',funding_source='tenant',provider_paid_at='2026-12-01T10:00:00Z',verified_at='2026-12-01T10:01:00Z')
    for name,code,kind in [('asset','1010','asset'),('liability','2010','liability')]:
        s+=ins('ledger_accounts',id=uid(name),account_code=code,account_name=name,account_class=kind)
    s+=ins('deposit_accounts',id=uid('deposit1'),tenant_profile_id=uid('tenant1'),lease_id=uid('lease1'),ledger_account_id=uid('liability'),required_minor=3500000,status='open')
    for n in (1,2):s+=ins('credit_accounts',id=uid('credit'+str(n)),tenant_identity_id=uid('identity'+str(n)),home_country_code='KE',status='building')
    for n in (1,2):
        s+=ins('organization_roles',id=uid('owner-role'+str(n)),organization_id=uid('org'+str(n)),code='workspace_owner',name='Synthetic owner')
        s+=f"INSERT INTO role_permissions(organization_id,organization_role_id,permission_id) SELECT '{uid('org'+str(n))}','{uid('owner-role'+str(n))}',id FROM permissions WHERE domain='workspace';\n"
        s+=ins('membership_roles',id=uid('owner-assignment'+str(n)),organization_id=uid('org'+str(n)),membership_id=uid('member'+str(n)),organization_role_id=uid('owner-role'+str(n)),access_scope='all_properties')
    return s

def cycle_source(name='cycle1',account='credit1',period='2026-12-01',with_payment=False,rule=105,funded=False,link=True):
    year,month,_=map(int,period.split('-'));end=datetime.date(year+month//12,month%12+1,1).isoformat()
    s=ins('credit_cycles',id=uid(name),credit_account_id=uid(account),score_policy_version_id='00000000-0000-4000-8000-000000000100',period_start=period,period_end=end,revision=1,status='provisional',facts_as_of='2027-01-02T00:00:00Z',verified_month=True)
    s+=ins('credit_cycle_inputs',id=uid(name+'input'),credit_cycle_id=uid(name),payment_obligation_id=uid('ob1'),tenant_profile_id=uid('tenant1'),amount_due_minor=3500000,paid_on_time_minor=1000000 if with_payment else 0,paid_in_grace_minor=0,paid_late_minor=0,unpaid_minor=2500000 if with_payment else 3500000,lender_funded_minor=1000000 if funded else 0,days_late=27,landlord_verified=True,property_verified=True,tenant_verified=True,payment_mode='flexible_portions',all_milestones_met=with_payment,arrears_carried=True,source_digest='a'*64)
    if with_payment and link:s+=ins('credit_input_payments',credit_cycle_input_id=uid(name+'input'),payment_allocation_id=uid('a1'),amount_minor=1000000,effective_paid_at='2026-12-01T10:00:00Z',funding_source='lender' if funded else 'tenant')
    s+=f"UPDATE credit_cycles SET status='final',finalized_at=CURRENT_TIMESTAMP,outcome_rule_id='00000000-0000-4000-8000-{rule:012}' WHERE id='{uid(name)}';\n"
    return s

def tests():
    cases=[]
    def case(name,sql,error=None):cases.append((name,sql,error))
    case('partial payment reduces balance exactly',allocation('a1')+assert_sql(f"SELECT balance_minor=2500000 FROM v_obligation_balances WHERE obligation_id='{uid('ob1')}'"))
    case('allocation cannot exceed confirmed cash',allocation('too-much',1000001),'23514')
    case('pending payment cannot fund rent',ins('payments',id=uid('pending'),provider_account_id=uid('provider1'),tenant_profile_id=uid('tenant1'),provider_reference='PENDING',amount_minor=1000,status='pending',funding_source='tenant')+allocation('a-pending',1000,payment_id=uid('pending')),'23514')
    case('duplicate provider payment reference rejected',ins('payments',provider_account_id=uid('provider1'),tenant_profile_id=uid('tenant1'),provider_reference='SYNTHETIC-PAY-1',amount_minor=1000,status='pending',funding_source='unknown'),'23505')
    case('cross-workspace foreign key rejected',ins('units',property_id=uid('property2'),unit_type_id=uid('type1'),unit_number='CROSS',physical_status='ready'),'23503')
    case('cross-currency allocation rejected',ins('payments',id=uid('foreign-currency'),currency_code='NGN',provider_account_id=uid('provider1'),tenant_profile_id=uid('tenant1'),provider_reference='NGN',amount_minor=1000,status='pending',funding_source='tenant')+allocation('a-ngn',1000,payment_id=uid('foreign-currency'))+'SET CONSTRAINTS fk_payment_allocations_payment_id IMMEDIATE;','23503')
    case('overlapping unit occupancy rejected',ins('unit_assignments',lease_id=uid('lease2'),unit_id=uid('unit1'),status='active',starts_on='2026-12-01'),'23P01')
    case('adjacent occupancy intervals allowed',f"UPDATE unit_assignments SET ends_on='2027-01-01',status='ended' WHERE id='{uid('assignment1')}';"+ins('unit_assignments',lease_id=uid('lease2'),unit_id=uid('unit1'),status='active',starts_on='2027-01-01'))
    case('issued rent amount is immutable',f"UPDATE invoice_lines SET subtotal_minor=1 WHERE id='{uid('line1')}';",'23514')
    case('issued deadline is immutable',f"UPDATE payment_obligations SET due_at='2027-01-01' WHERE id='{uid('ob1')}';",'23514')
    case('confirmed paid date is immutable',f"UPDATE payments SET provider_paid_at='2026-12-08' WHERE id='{uid('pay1')}';",'23514')
    case('posted balanced journal accepted',journal('good-journal'))
    case('unbalanced journal rejected',journal('bad-journal',True),'23514')
    case('posted journal lines cannot change',journal('frozen-journal')+'SET CONSTRAINTS ALL IMMEDIATE;'+f"UPDATE journal_postings SET amount_minor=999 WHERE journal_entry_id='{uid('frozen-journal')}';",'23514')
    case('over-refund cannot consume allocated cash',allocation('a1',900000)+ins('refunds',payment_id=uid('pay1'),provider_account_id=uid('provider1'),idempotency_key='refund-excess',amount_minor=200000,status='requested',reason='Synthetic refund'),'23514')
    case('allocation release is bounded by original apply',allocation('a1',500000)+allocation('release',500001,entry_type='release',reverses_allocation_id=uid('a1')),'23514')
    case('negative deposit balance rejected',journal('deposit-journal')+ins('deposit_movements',deposit_account_id=uid('deposit1'),movement_kind='deduction',signed_amount_minor=-100,journal_entry_id=uid('deposit-journal'),effective_at='2026-12-15T00:00:00Z',reason='Synthetic invalid deduction'),'23514')
    case('rent shares cannot duplicate the full charge',ins('tenant_profiles',id=uid('co-tenant'),tenant_identity_id=uid('identity2'),customer_number='CO',display_name='Synthetic co-tenant',status='active')+ins('lease_parties',lease_id=uid('lease1'),tenant_profile_id=uid('co-tenant'),party_role='co_tenant',rent_share_basis_points=10000,starts_on='2026-01-01'),'23514')
    case('credit sources cannot target a different person',cycle_source(account='credit2'),'23514')
    case('same obligation cannot manufacture another credit month',cycle_source(period='2026-11-01'),'23514')
    case('credit payment buckets require allocation evidence',cycle_source(with_payment=True,link=False),'23514')
    case('real credit source and ordered score event accepted',allocation('a1')+cycle_source(with_payment=True,rule=101)+ins('credit_recalculation_runs',id=uid('run1'),credit_account_id=uid('credit1'),score_policy_version_id='00000000-0000-4000-8000-000000000100',reason='Synthetic assessment',status='running',source_cutoff_at='2027-01-02T00:00:00Z',algorithm_hash='0'*64)+ins('credit_score_events',credit_account_id=uid('credit1'),recalculation_run_id=uid('run1'),credit_cycle_id=uid('cycle1'),score_rule_id='00000000-0000-4000-8000-000000000101',sequence=1,event_kind='cycle_result',computed_delta=-30,previous_score=500,result_score=470,effective_at='2027-01-01T00:00:00Z',evidence_digest='b'*64))
    case('lender-funded rent cannot earn positive points',f"UPDATE payments SET funding_source='lender' WHERE id='{uid('pay1')}';"+allocation('a1')+cycle_source(with_payment=True,funded=True),'23514')
    case('landlord database role cannot read global tenant identity',"SET LOCAL ROLE rw_rental_app; SELECT * FROM tenant_identities;",'42501')
    case('workspace row security hides other landlords',f"SELECT set_config('app.organization_id','{uid('org1')}',true); SELECT set_config('app.user_id','{uid('user1')}',true); SET LOCAL ROLE rw_rental_app;"+assert_sql('SELECT COUNT(*)=1 FROM properties'))
    case('workspace row security blocks cross-workspace writes',f"SELECT set_config('app.organization_id','{uid('org1')}',true); SELECT set_config('app.user_id','{uid('user1')}',true); SET LOCAL ROLE rw_rental_app;"+ins('unit_types',organization_id=uid('org2'),code='FORBIDDEN',name='Forbidden'),'42501')
    case('core role cannot forge credit source facts',"SET LOCAL ROLE rw_rental_app; SELECT * FROM credit_cycle_inputs;",'42501')
    case('completed transfer cannot omit its new assignment',ins('unit_transfers',tenant_profile_id=uid('tenant1'),old_assignment_id=uid('assignment1'),target_unit_id=uid('unit2'),effective_on='2027-01-01',status='completed',idempotency_key='broken-transfer'),'23514')
    # A reversed final portion reopens the original obligation rather than changing its amount.
    reverse=allocation('a1')+allocation('release1',entry_type='release',reverses_allocation_id=uid('a1'))
    reverse+=ins('provider_webhook_events',id=uid('reversal-event'),provider_account_id=uid('provider1'),provider_event_key='REV-1',event_type='reversed',payload_sha256='f'*64,signature_verified_at='2026-12-10T00:00:00Z',received_at='2026-12-10T00:00:00Z',processing_status='processed')
    reverse+=ins('payment_reversals',payment_id=uid('pay1'),provider_event_id=uid('reversal-event'),amount_minor=1000000,reason='Synthetic chargeback',effective_at='2026-12-10T00:00:00Z')
    reverse+=assert_sql(f"SELECT balance_minor=3500000 FROM v_obligation_balances WHERE obligation_id='{uid('ob1')}'")
    case('reversal plus allocation release reopens balance',reverse)
    role=f"SELECT set_config('app.organization_id','{uid('org1')}',true); SELECT set_config('app.user_id','{uid('user1')}',true); SET LOCAL ROLE rw_rental_app;"
    case('rental runtime role can allocate verified rent',role+allocation('runtime-allocation'))
    outbox=dict(aggregate_type='invoice',aggregate_id=uid('invoice1'),event_type='invoice.issued',event_key='synthetic-outbox',redacted_payload={},available_at='2026-12-01T00:00:00Z')
    case('rental command can commit workspace outbox event',role+ins('outbox_events',organization_id=uid('org1'),**outbox))
    case('rental role cannot publish private global credit event',role+ins('outbox_events',**outbox),'42501')
    transfer=ins('unit_transfers',id=uid('transfer'),tenant_profile_id=uid('tenant1'),old_assignment_id=uid('assignment1'),target_unit_id=uid('unit2'),effective_on='2027-01-01',status='requested',idempotency_key='good-transfer')
    transfer+=ins('transfer_quotes',id=uid('quote'),unit_transfer_id=uid('transfer'),version=1,old_term_id=uid('term1'),new_term_id=uid('term2'),proration_basis='actual_calendar_days',expires_at='2027-01-02T00:00:00Z',accepted_at='2026-12-15T00:00:00Z')
    transfer+=f"UPDATE unit_assignments SET ends_on='2027-01-01',status='ended' WHERE id='{uid('assignment1')}'; UPDATE leases SET ends_on='2027-01-01',status='ended' WHERE id='{uid('lease1')}';"
    transfer+=ins('unit_assignments',id=uid('assignment2'),lease_id=uid('lease2'),unit_id=uid('unit2'),status='active',starts_on='2027-01-01')
    transfer+=f"UPDATE unit_transfers SET new_assignment_id='{uid('assignment2')}',accepted_quote_id='{uid('quote')}',accepted_by_user_id='{uid('user1')}',approved_by_membership_id='{uid('member1')}',completed_at=CURRENT_TIMESTAMP,status='completed' WHERE id='{uid('transfer')}';"
    transfer+=assert_sql(f"SELECT tenant_identity_id='{uid('identity1')}' FROM tenant_profiles WHERE id='{uid('tenant1')}'",'identity must survive transfer')
    case('complete unit switch preserves portable tenant identity',transfer)
    source=next(s for n,s,e in cases if n=='real credit source and ordered score event accepted')
    case('monthly score event cannot be awarded twice',source+ins('credit_score_events',credit_account_id=uid('credit1'),recalculation_run_id=uid('run1'),credit_cycle_id=uid('cycle1'),score_rule_id='00000000-0000-4000-8000-000000000101',sequence=2,event_kind='cycle_result',computed_delta=-30,previous_score=470,result_score=440,effective_at='2027-01-01T00:00:00Z',evidence_digest='c'*64),'23505')
    case('score ledger rejects a fabricated result',source.replace('470,','200,'),'23514')
    doc=ins('documents',id=uid('doc1'),tenant_identity_id=uid('identity1'),uploaded_by_user_id=uid('user1'),storage_key='private/synthetic-report',sha256='a'*64,mime_type='application/pdf',document_type='credit_report',encryption_key_ref='synthetic/key')
    share=doc+ins('credit_recalculation_runs',id=uid('report-run'),credit_account_id=uid('credit1'),score_policy_version_id='00000000-0000-4000-8000-000000000100',reason='Baseline',status='completed',completed_at='2026-12-01T00:00:00Z',source_cutoff_at='2026-12-01T00:00:00Z',algorithm_hash='0'*64)
    share+=ins('score_snapshots',id=uid('snapshot'),credit_account_id=uid('credit1'),score_policy_version_id='00000000-0000-4000-8000-000000000100',recalculation_run_id=uid('report-run'),score=500,verified_month_count=0,has_active_arrears=False,is_stale=False,facts_as_of='2026-12-01T00:00:00Z',calculated_at='2026-12-01T00:00:00Z',source_digest='a'*64)
    share+=ins('credit_reports',id=uid('report'),tenant_identity_id=uid('identity1'),score_snapshot_id=uid('snapshot'),report_number='SYNTHETIC-REPORT',report_digest='a'*64,artifact_document_id=uid('doc1'),issued_at='2026-12-01T00:00:00Z',valid_until='2099-01-03T00:00:00Z')
    share+=ins('report_recipients',id=uid('recipient'),tenant_identity_id=uid('identity1'),display_name='Synthetic report recipient')
    share+=ins('tenant_consents',id=uid('consent'),tenant_identity_id=uid('identity1'),report_recipient_id=uid('recipient'),purpose='report_sharing',notice_version='synthetic-v1',data_scope={'score':True},granted_by_user_id=uid('user1'),granted_at='2026-01-01T00:00:00Z',expires_at='2099-01-03T00:00:00Z')
    share+=ins('report_share_grants',id=uid('grant'),credit_report_id=uid('report'),tenant_consent_id=uid('consent'),report_recipient_id=uid('recipient'),token_hash='synthetic-token-hash',expires_at='2099-01-02T00:00:00Z',created_by_user_id=uid('user1'))
    case('valid consent allows current report grant',share+assert_sql(f"SELECT rw_share_is_current('{uid('grant')}')"))
    case('revocation stops an existing share link',share+f"UPDATE tenant_consents SET revoked_at=CURRENT_TIMESTAMP WHERE id='{uid('consent')}';"+assert_sql(f"SELECT NOT rw_share_is_current('{uid('grant')}')"))
    case('expiry stops an existing share link',share+assert_sql(f"SELECT NOT rw_share_is_current('{uid('grant')}','2099-01-04T00:00:00Z')"))
    from validation_revision import additional_tests
    return cases+additional_tests(cases)

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--socket',required=True);ap.add_argument('--port',default='55481');ap.add_argument('--database',required=True);ap.add_argument('--user',required=True);args=ap.parse_args()
    cmd=['/opt/homebrew/opt/libpq/bin/psql','-X','-h',args.socket,'-p',args.port,'-U',args.user,'-d',args.database,'-v','ON_ERROR_STOP=1','-q']
    prefix="\\set VERBOSITY verbose\nBEGIN;\nCREATE FUNCTION pg_temp.rw_assert(ok boolean,msg text) RETURNS void LANGUAGE plpgsql AS $$BEGIN IF ok IS DISTINCT FROM true THEN RAISE EXCEPTION '%',msg; END IF; END $$;\nSET LOCAL search_path=pg_temp,public;\n"+fixture()+'SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;\n'
    result=[]
    for name,sql,error in tests():
        p=subprocess.run(cmd,input=prefix+sql+'\nSET CONSTRAINTS ALL IMMEDIATE;\nROLLBACK;\n',capture_output=True,text=True)
        okay=(p.returncode==0) if error is None else (p.returncode!=0 and error in p.stderr)
        row={'name':name,'passed':okay,'expected_sqlstate':error}
        if not okay:row['stderr']=p.stderr[-4000:]
        result.append(row);print(('PASS' if okay else 'FAIL')+' '+name)
        if not okay:print(p.stderr[-2000:])
    report={'database':args.database,'engine':'PostgreSQL 17.11','cases':result,'passed':sum(x['passed'] for x in result),'total':len(result)}
    (OUT/'validation-report.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f"{report['passed']}/{report['total']} integration checks passed")
    raise SystemExit(0 if report['passed']==report['total'] else 1)

if __name__=='__main__':main()
