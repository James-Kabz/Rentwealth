-- Illustrative seed, disabled credit policy/products. IDs are deterministic for documentation/tests.
INSERT INTO countries(code,name,default_timezone) VALUES
 ('KE','Kenya','Africa/Nairobi'),('NG','Nigeria','Africa/Lagos'),('GB','United Kingdom','Europe/London') ON CONFLICT DO NOTHING;
INSERT INTO currencies(code,name,minor_unit_exponent) VALUES
 ('KES','Kenyan shilling',2),('NGN','Nigerian naira',2),('GBP','Pound sterling',2),('USD','US dollar',2),('JPY','Japanese yen',0),('BHD','Bahraini dinar',3) ON CONFLICT DO NOTHING;
INSERT INTO payment_providers(id,code,display_name,adapter_key) VALUES
 ('00000000-0000-4000-8000-000000000001','paystack','Paystack','paystack') ON CONFLICT DO NOTHING;
-- No market is made live by a migration or a country code.
INSERT INTO market_payment_capabilities(provider_id,country_code,currency_code,channel,status) VALUES
 ('00000000-0000-4000-8000-000000000001','KE','KES','mpesa','testing') ON CONFLICT DO NOTHING;
-- Reference capability catalog only; no platform users or authority approvals are seeded.
INSERT INTO permissions(id,code,description,domain) VALUES('1330d644-d2b5-5e99-932d-81698b61ea3d','properties.view','View authorized property details','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('76a8831e-d80e-5d98-bea5-375c770841e1','properties.manage','Edit properties and units','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('6b78e971-be42-560f-ae2a-fc901e138e1e','tenants.view','View lease-bound tenant records','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('495c8daf-03e1-51f1-ae5e-cd99dffee41c','leases.manage','Issue invitations and manage leases','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('7790eda6-66c2-547d-a40a-8ec88ec5f2f0','payments.view','Read authorized rent payments','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('ef545576-f1ec-511b-aac1-194ad8061b15','payments.reconcile','Match and reconcile confirmed payments','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('29f1429a-ed76-59d7-bdf2-74c3ab7f492e','invoices.manage','Issue rent invoices and corrections','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('5dbc8064-6b75-5c27-9d84-cae2bb05195a','statements.view','View authorized owner statements','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('0790cbff-ed9a-5396-85ed-079055dc40ac','maintenance.manage','Handle maintenance on assigned buildings','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('d472774d-3747-52fe-aca3-f0b9d697a7d2','team.manage','Invite and assign workspace staff','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('cc3f63b9-20b6-5b53-aed8-ec29d1fda9c3','settings.manage','Edit workspace settings','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('af0dfed0-a299-5dcf-b240-dc432bd75429','payouts.manage','Submit payout routing changes','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('68f59f44-133b-5ec9-b844-fd034a124e26','verification.submit','Submit applicant and property-authority evidence','workspace') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('18fa12c3-43a5-58b5-9015-41b960b222fc','workspaces.manage','Oversee platform workspaces without private scores','platform') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('b1ca8c94-015c-5979-8e1b-c4a9963aca40','verification.review','Review ownership and identity evidence','platform') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('e151f77b-9fd6-5f8f-910e-276fcc2042ec','platform.roles.manage','Manage internal role assignments','platform') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('df9de36f-79ff-5897-ae73-f927a1acbf59','credit.case.read','Read tenant facts only through an approved review case','platform') ON CONFLICT(code) DO NOTHING;
INSERT INTO permissions(id,code,description,domain) VALUES('65d6f96b-1f7e-58e5-9ca8-e58f4b46a531','credit.case.authorize','Independently authorize a bounded credit-review case','platform') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform_roles(id,code,name) VALUES('e6144d5b-6a50-5625-b264-4fbfa212ad11','super_admin','Super Admin') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code='super_admin' AND p.code='workspaces.manage' ON CONFLICT DO NOTHING;
INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code='super_admin' AND p.code='verification.review' ON CONFLICT DO NOTHING;
INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code='super_admin' AND p.code='platform.roles.manage' ON CONFLICT DO NOTHING;
INSERT INTO platform_roles(id,code,name) VALUES('68ee924b-1da6-5efa-ab3f-081de49e6707','ownership_verifier','Ownership Verifier') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code='ownership_verifier' AND p.code='verification.review' ON CONFLICT DO NOTHING;
INSERT INTO platform_roles(id,code,name) VALUES('408ec6ac-74be-5fa2-b41a-12fce99d17b4','credit_reviewer','Credit Reviewer') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code='credit_reviewer' AND p.code='credit.case.read' ON CONFLICT DO NOTHING;
INSERT INTO platform_roles(id,code,name) VALUES('452b89ed-ae58-5519-8771-1f38bb6d565c','privacy_officer','Privacy Officer') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform_role_permissions(platform_role_id,permission_id) SELECT r.id,p.id FROM platform_roles r,permissions p WHERE r.code='privacy_officer' AND p.code='credit.case.authorize' ON CONFLICT DO NOTHING;
