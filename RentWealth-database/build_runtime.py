from pathlib import Path
from model import TABLES
OUT=Path(__file__).parent

sql=['-- Generated append-only guards and workspace isolation. No application role owns tables.', 'BEGIN;',
'''CREATE FUNCTION rw_current_org() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULLIF(current_setting('app.organization_id',true),'')::uuid $$;''',
'''CREATE FUNCTION rw_current_user() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULLIF(current_setting('app.user_id',true),'')::uuid $$;''',
'''DO $$BEGIN
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_rental_app') THEN CREATE ROLE rw_rental_app NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_credit_service') THEN CREATE ROLE rw_credit_service NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_platform_service') THEN CREATE ROLE rw_platform_service NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='rw_identity_service') THEN CREATE ROLE rw_identity_service NOLOGIN NOSUPERUSER NOBYPASSRLS; END IF;
END $$;''', 'REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;',
'REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;',
'GRANT USAGE ON SCHEMA public TO rw_rental_app, rw_credit_service, rw_platform_service, rw_identity_service;',
'GRANT EXECUTE ON FUNCTION rw_current_org(),rw_current_user() TO rw_rental_app,rw_credit_service,rw_platform_service,rw_identity_service;',
'GRANT rw_rental_app TO rw_credit_service,rw_platform_service;']
for t in TABLES.values():
    if t.immutable:
        sql.append(f'CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON {t.name} FOR EACH ROW EXECUTE FUNCTION rw_reject_mutation();')
    else:sql.append(f'CREATE TRIGGER touch_updated_at BEFORE UPDATE ON {t.name} FOR EACH ROW EXECUTE FUNCTION rw_touch_updated_at();')
    if t.org:
        sql.extend([f'ALTER TABLE {t.name} ENABLE ROW LEVEL SECURITY;',f'ALTER TABLE {t.name} FORCE ROW LEVEL SECURITY;',
            f'CREATE POLICY workspace_isolation ON {t.name} USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());',
            f'GRANT SELECT,INSERT'+('' if t.immutable else ',UPDATE')+f' ON {t.name} TO '+('rw_credit_service;' if t.name in ('credit_cycle_inputs','credit_input_payments','credit_cycle_exclusions') else 'rw_rental_app;')])
sql.extend([
'''ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE organizations FORCE ROW LEVEL SECURITY;
CREATE POLICY organization_context ON organizations USING (id=rw_current_org())
 WITH CHECK (id=rw_current_org() AND rw_current_user() IS NOT NULL);
GRANT SELECT,INSERT,UPDATE ON organizations TO rw_rental_app;''',
'''GRANT SELECT ON countries,currencies,payment_providers,market_payment_capabilities,permissions,plans,plan_prices,plan_entitlements,notification_templates TO rw_rental_app;''',
'''GRANT SELECT,INSERT,UPDATE ON users,tenant_identities,documents,tenant_verifications,tenant_consents,document_access_grants TO rw_identity_service;''',
'''GRANT SELECT ON tenant_identities,tenant_verifications,tenant_consents,documents TO rw_credit_service;''',
'''GRANT SELECT,INSERT,UPDATE ON credit_accounts,credit_cycles,credit_recalculation_runs,credit_disputes,credit_risk_flags,tenant_consents,report_share_grants TO rw_credit_service;''',
'''GRANT SELECT,INSERT ON credit_score_events,score_snapshots,credit_reports,report_access_logs TO rw_credit_service;''',
'''GRANT SELECT ON score_policy_versions,score_rules,credit_market_rules TO rw_credit_service;''',
'''GRANT SELECT,INSERT,UPDATE ON platform_admins,platform_roles,platform_admin_role_assignments,plans,plan_prices,plan_entitlements,score_policy_versions,score_rules,credit_market_rules,payment_providers,market_payment_capabilities,notification_templates,referrals,referral_rewards TO rw_platform_service;''',
'''GRANT SELECT,INSERT ON platform_audit_logs TO rw_platform_service;''',
'''ALTER TABLE outbox_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE outbox_events FORCE ROW LEVEL SECURITY;
CREATE POLICY workspace_outbox ON outbox_events USING (organization_id=rw_current_org()) WITH CHECK (organization_id=rw_current_org());
CREATE POLICY private_service_outbox ON outbox_events TO rw_credit_service,rw_platform_service USING (organization_id IS NULL) WITH CHECK (organization_id IS NULL);
GRANT SELECT,INSERT,UPDATE ON outbox_events TO rw_rental_app;''',
'GRANT EXECUTE ON FUNCTION rw_validate_payment(uuid),rw_validate_obligation(uuid) TO rw_rental_app;',
'''-- Trigger functions execute on writes; direct mutation helper functions are not public APIs.
GRANT EXECUTE ON FUNCTION rw_share_is_current(uuid,timestamptz) TO rw_credit_service;''',
'''CREATE VIEW v_obligation_balances WITH (security_invoker=true) AS
SELECT o.organization_id,o.id AS obligation_id,o.currency_code,o.tenant_profile_id,l.invoice_id,o.due_at,o.grace_ends_at,l.charge_kind,
 o.amount_minor+COALESCE(adj.total,0) AS adjusted_due_minor,COALESCE(a.total,0) AS paid_minor,
 o.amount_minor+COALESCE(adj.total,0)-COALESCE(a.total,0) AS balance_minor,
 CASE WHEN CURRENT_TIMESTAMP>o.grace_ends_at THEN o.amount_minor+COALESCE(adj.total,0)-COALESCE(a.total,0) ELSE 0 END AS overdue_minor
FROM payment_obligations o JOIN invoice_lines l ON l.id=o.invoice_line_id JOIN invoices i ON i.id=l.invoice_id
LEFT JOIN LATERAL(SELECT SUM(signed_amount_minor) AS total FROM obligation_adjustments WHERE payment_obligation_id=o.id)adj ON true
LEFT JOIN LATERAL(SELECT SUM(CASE WHEN entry_type='apply' THEN amount_minor ELSE -amount_minor END) AS total FROM payment_allocations WHERE payment_obligation_id=o.id)a ON true
WHERE o.status='active' AND i.status='issued';''',
'''CREATE VIEW v_invoice_balances WITH (security_invoker=true) AS
SELECT i.organization_id,i.id AS invoice_id,i.invoice_number,i.currency_code,i.tenant_profile_id,i.lease_id,
 COALESCE(SUM(b.adjusted_due_minor),0) AS amount_due_minor,COALESCE(SUM(b.paid_minor),0) AS paid_minor,
 COALESCE(SUM(b.balance_minor),0) AS balance_minor,COALESCE(SUM(b.overdue_minor),0) AS overdue_minor
FROM invoices i LEFT JOIN v_obligation_balances b ON b.invoice_id=i.id WHERE i.status='issued'
GROUP BY i.organization_id,i.id,i.invoice_number,i.currency_code,i.tenant_profile_id,i.lease_id;''',
'''CREATE VIEW v_unallocated_cash WITH (security_invoker=true) AS
SELECT p.organization_id,p.id AS payment_id,p.tenant_profile_id,p.currency_code,
 p.amount_minor-COALESCE(a.total,0)-COALESCE(r.total,0)-COALESCE(f.total,0) AS unallocated_minor
FROM payments p
LEFT JOIN LATERAL(SELECT SUM(CASE WHEN entry_type='apply' THEN amount_minor ELSE -amount_minor END) AS total FROM payment_allocations WHERE payment_id=p.id)a ON true
LEFT JOIN LATERAL(SELECT SUM(amount_minor) AS total FROM payment_reversals WHERE payment_id=p.id)r ON true
LEFT JOIN LATERAL(SELECT SUM(amount_minor) AS total FROM refunds WHERE payment_id=p.id AND status NOT IN ('failed','cancelled'))f ON true
WHERE p.status='confirmed';''',
'''CREATE VIEW v_deposit_balances WITH (security_invoker=true) AS
SELECT d.organization_id,d.id AS deposit_account_id,d.currency_code,d.tenant_profile_id,d.lease_id,
 COALESCE(m.total,0) AS liability_minor,COALESCE(r.total,0) AS reserved_refund_minor,
 COALESCE(m.total,0)-COALESCE(r.total,0) AS available_minor
FROM deposit_accounts d
LEFT JOIN LATERAL(SELECT SUM(signed_amount_minor) AS total FROM deposit_movements WHERE deposit_account_id=d.id)m ON true
LEFT JOIN LATERAL(SELECT SUM(amount_minor) AS total FROM refunds WHERE deposit_account_id=d.id AND status IN ('requested','approved','processing'))r ON true;''',
'''CREATE VIEW v_unit_availability WITH (security_invoker=true) AS
SELECT u.organization_id,u.id AS unit_id,u.property_id,u.unit_number,u.currency_code,
 CASE WHEN u.physical_status<>'ready' THEN u.physical_status
 WHEN EXISTS(SELECT 1 FROM unit_assignments a WHERE a.unit_id=u.id AND a.status IN ('active','ended')
 AND a.starts_on<=(CURRENT_TIMESTAMP AT TIME ZONE p.timezone)::date AND (a.ends_on IS NULL OR a.ends_on>(CURRENT_TIMESTAMP AT TIME ZONE p.timezone)::date)) THEN 'occupied'
 WHEN EXISTS(SELECT 1 FROM unit_assignments a WHERE a.unit_id=u.id AND a.status='reserved') THEN 'reserved'
 ELSE 'vacant' END AS availability
FROM units u JOIN properties p ON p.id=u.property_id;''',
'''GRANT SELECT ON v_obligation_balances,v_invoice_balances,v_unallocated_cash,v_deposit_balances,v_unit_availability TO rw_rental_app;''',
'COMMIT;'])
(OUT/'03_views_and_access.sql').write_text('\n\n'.join(sql)+'\n')

seed='''-- Illustrative seed, disabled credit policy/products. IDs are deterministic for documentation/tests.
BEGIN;
INSERT INTO countries(code,name,default_timezone) VALUES
 ('KE','Kenya','Africa/Nairobi'),('NG','Nigeria','Africa/Lagos'),('GB','United Kingdom','Europe/London');
INSERT INTO currencies(code,name,minor_unit_exponent) VALUES
 ('KES','Kenyan shilling',2),('NGN','Nigerian naira',2),('GBP','Pound sterling',2),('USD','US dollar',2),('JPY','Japanese yen',0),('BHD','Bahraini dinar',3);
INSERT INTO payment_providers(id,code,display_name,adapter_key) VALUES
 ('00000000-0000-4000-8000-000000000001','paystack','Paystack','paystack');
-- No market is made live by a migration or a country code.
INSERT INTO market_payment_capabilities(provider_id,country_code,currency_code,channel,status) VALUES
 ('00000000-0000-4000-8000-000000000001','KE','KES','mpesa','testing');
INSERT INTO score_policy_versions(id,policy_code,version,country_code,status,baseline_score,floor_score,ceiling_score,
 minimum_verified_months,inactive_after_days,algorithm_hash)
VALUES('00000000-0000-4000-8000-000000000100','RW_RENT_BEHAVIOR',1,'KE','draft',500,300,850,6,60,repeat('0',64));
INSERT INTO score_rules(id,score_policy_version_id,rule_code,priority,points_delta,description) VALUES
 ('00000000-0000-4000-8000-000000000101','00000000-0000-4000-8000-000000000100','arrears_carried',1,-30,'Highest priority; active unpaid arrears at month end. No simultaneous late penalty.'),
 ('00000000-0000-4000-8000-000000000102','00000000-0000-4000-8000-000000000100','late',2,-15,'Agreed deadline/grace or milestone missed; portions paid on time are not irregularity.'),
 ('00000000-0000-4000-8000-000000000103','00000000-0000-4000-8000-000000000100','within_grace',3,10,'Illustrative optional grace tier after due date, before configured grace deadline.'),
 ('00000000-0000-4000-8000-000000000104','00000000-0000-4000-8000-000000000100','plan_met',4,15,'Approved installment plan met on schedule.'),
 ('00000000-0000-4000-8000-000000000105','00000000-0000-4000-8000-000000000100','full_on_time',5,25,'Full monthly rent share paid by its agreed deadline; one award for all portions.'),
 ('00000000-0000-4000-8000-000000000106','00000000-0000-4000-8000-000000000100','inactivity',6,0,'Delta derived from explicitly configured decay rate. Disabled while rate is NULL.'),
 ('00000000-0000-4000-8000-000000000107','00000000-0000-4000-8000-000000000100','funded_no_reward',7,0,'Lender-funded rent clears debt but does not create positive rent behavior points.');
INSERT INTO credit_market_rules(score_policy_version_id,currency_code,minimum_monthly_rent_minor,grace_tier_days) VALUES
 ('00000000-0000-4000-8000-000000000100','KES',100000,2);
-- KES 1,000 minimum rent above is an explicit demo placeholder, NOT an agreed live threshold.
COMMIT;
'''
(OUT/'04_reference_seed.sql').write_text(seed)
print('Generated runtime access/views and draft reference seed.')

# R3 role catalog is independent of organization creation.
import build_rbac

access=OUT/'03_views_and_access.sql'
base=access.read_text().rsplit('COMMIT;',1)[0]
access.write_text(base+'\n'+(OUT/'revision_access.sql').read_text()+'\nCOMMIT;\n')

import build_workspace_bootstrap

import build_invariants
