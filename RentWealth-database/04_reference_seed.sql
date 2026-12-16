-- Illustrative seed, disabled credit policy/products. IDs are deterministic for documentation/tests.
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
