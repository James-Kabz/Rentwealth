# RentWealth Laravel database foundation — R3

**126 tables, 1,354 columns and 464 foreign-key constraints; 130 migrations, 126 business models, 920 Eloquent relationships.** Targets PHP 8.4+, installed Laravel 12 and PostgreSQL 17+. Uses the same canonical schema as `../RentWealth-database`.

This is the revised database/model foundation for rent portions, multi-currency data, landlord/agency teams, property authority and tenant-controlled score tracking/reports. It does not contain loan applications, lender accounts, loan servicing or bureau integrations. The Next.js prototype remains a separate demo. HTTP endpoints, Vue screens, workers and real integrations are not implemented by these migrations.

## Files

- `database/migrations/`: one reviewable creation migration per business table, PostgreSQL preflight and three constraint/security migrations.
- `database/sql/`: generated forward/down constraint SQL, financial/score/authority invariants, RLS/views and reference seeds.
- `src/Models/`: UUID Eloquent models, all FK/inverse relationships, casts, hidden secret fields and organization/append-only traits.
- `src/Authorization/`: `PropertyPermissions`, `TenantScorePermissions` and `WorkspaceRoleBootstrap` helpers for policy/command integration.
- `src/Tenancy/`: fail-closed organization scope and transaction-local actor/workspace context.
- `config/role-templates.json`: six workspace templates with exact default capabilities.
- `docs/model-map.json`, `docs/schema-manifest.json`: generated relationships and every column/constraint.
- `tests/`: Laravel integration cases and rollback-only SQL/reference tests.

## Fresh local installation

```sh
composer install
cp .env.example .env
# Configure an EMPTY PostgreSQL 17+ database and trusted migration credentials.
php artisan migrate --force
php artisan db:seed --class='RentWealth\Database\Seeders\ReferenceDataSeeder' --force
```

The console harness is included for migrations/tests. The library auto-discovers `RentWealthServiceProvider` when installed in a Laravel host. `config/rentwealth.php` controls migration loading. The seed creates no real users, approvals or live payment market. Its score policy is draft and Kenya/M-Pesa capability is testing, so live checkout remains disabled.

This is an **unreleased fresh-install baseline**. Do not run it over a database that has the old December 15 migrations. See `docs/UPGRADE-FROM-V1.md`; compare against your actual installed schema before preparing forward migrations. Rollback removes scratch data and is not a production business workflow.

## Access and relationships

Use `WorkspaceSession` only after authenticating the actor and authorizing the workspace membership or specific platform review case. It owns the outer transaction, sets context locally and clears it after success/failure. Organization-scoped models throw without that context and reject organization reassignment. IDs remain globally unique UUID primary keys; additional composite organization/currency/application-revision FKs enforce boundaries in PostgreSQL.

```php
// Inside the already-authorized WorkspaceSession callback:
$property = Property::findOrFail($propertyId);
app(PropertyPermissions::class)->authorize($actor, $property, 'leases.manage');
$leases = $property->leases()->with('unitAssignments.unit')->get();
```

The trusted short-signup command creates the user, draft organization and active owner membership, binds that context and calls `WorkspaceRoleBootstrap::provision()`. This idempotently creates the six workspace templates and creator role. It grants no platform roles and no property verification. Staff invite acceptance, role assignment approval and API resources remain host-application commands; never mass-assign client role/scope fields.

Examples of generated relationships:

```php
Property::with(['propertyOwnerships.propertyOwner', 'managementAgreements']);
OrganizationMembership::with(['membershipRolesViaMembership.organizationRole', 'propertyOwnerMembershipsViaMembership']);
VerificationApplication::with(['currentRevision', 'verificationDecisions', 'verificationApplicationEvents']);
PaymentIntent::with(['paymentIntentTargets.paymentObligation', 'payoutRoute']);
CreditAccount::with(['creditCycles', 'creditScoreEvents', 'scoreSnapshots']);
```

All models are guarded against mass assignment. Assign validated command fields explicitly. Secret/ciphertext/token-hash/storage-key columns are hidden; API resources still need field-level authorization. `*_ciphertext` columns represent application-managed envelope encryption, so do not double-encrypt them with an implicit cast. Documents need private storage/scanning and retention handling in the host application.

Workspace team access is capability plus all/assigned/owned-property scope. Represented owner access requires a membership binding and effective ownership. Platform roles are separate, and ordinary admins/ownership verifiers have no blanket tenant-score access. `TenantScorePermissions::owns()` is for tenant-owned accounts; `allowsCase()` checks a named, independently approved dispute/fraud grant. A private credit handler must durably log every allowed/denied access in `credit_review_access_logs`; generic admin audit must not copy score values. Use the dedicated credit database role/connection for these operations. Helpers alone do not wire authentication or endpoint authorization.

See the design's `PERMISSIONS.md` for the full matrix. Never add a global super-admin bypass that ignores tenant report consent or case grants.

## Domain constraints

- Rent and SaaS funds are separate. Only confirmed provider evidence plus allocation reduces a balance. Intent targets are exact requests, not cash. Posted journals balance; reversals/refunds/allocations preserve cash conservation.
- Amounts are integer currency minor units. KES 35,000 = 3,500,000; use each currency exponent, retain currency FKs and serialize unsafe JavaScript-size integers as strings. No FX conversion is provided.
- Leases bind to a property; dated assignments/terms and transfer quotes preserve unit upgrades and portable tenant identity. Temporal exclusion constraints prevent overlaps.
- Identity/property authority are independent, property-specific, versioned applications. Required independent checks, reviewer reasons, no self-review, expiry/revocation and manager mandates are database guarded. No editable verified-cache column activates a property.
- First/new tenant invitation and checkout have database authority gates. Checkout also requires merchant/channel/country/currency and verified payout routing. Payout destination changes require a new verified account.
- Private scores use verified rent evidence, one outcome per closed month, policy versions, ordered events and immutable snapshots. Portions do not multiply awards. Administrative payment blocks require exclusion/review rather than a tenant penalty. No manual numeric score editing.
- Tenant reports require matching tenant consent, recipient, purpose and finite share expiry. Consent/share scope cannot be silently expanded; revocation closes hosted access. Downloads already obtained cannot be recalled.

Some constraints defer to transaction end. Create invoice headers, lines and obligations together; build journals as drafts, add postings and then post atomically. `current_revision_id` belongs to the same application through an additional composite FK. No accounting/history model uses indiscriminate soft deletion.

## Testing and regeneration

Use an isolated database ending `_test`, never a client database:

```sh
APP_ENV=testing DB_DATABASE=rentwealth_test php tests/integration.php
python3 tests/reference/validate_database.py --socket /your/pg/socket --port 5432 --database rentwealth_test --user scratch_owner
python3 tests/reference/credit_reference.py
```

Actual results are recorded in `docs/verification.json`, `docs/schema-parity.json`, `docs/php-lint.json` and test reports. Checks cover generated column/FK/relationship parity, scoped access, authority workflow, cash/score invariants and migration rollback/remigration. They do not establish production compliance, provider onboarding or bank adoption of the draft rent indicator.

Regeneration is for this unreleased baseline only: run the canonical builders, then `python3 tools/generate.py ../RentWealth-database`. It removes obsolete generated model/migration files. Once a database is deployed, create forward migrations; never rewrite applied history. Preserve handcrafted command/policy code separately from generated models.

Private scoring jobs process each source workspace with a dedicated read-only service membership and transaction-local context. The private credit database role can aggregate immutable score facts across workspaces; the monthly finalization guard checks payment blocks across the same portable identity. That role is never assigned to ordinary platform administrators or tenants. Job handlers and durable access auditing remain host-application responsibilities.
