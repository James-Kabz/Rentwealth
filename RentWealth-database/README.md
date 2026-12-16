# RentWealth database design — R3

Revised for landlord/agency teams, property ownership and management-authority review, rent portions, and tenant-controlled score history and reports. **126 tables, 1,354 columns and 464 foreign-key constraints. PostgreSQL 17+.** This is the current unreleased database baseline. Read the Laravel upgrade notes before using it with an existing installation.

## Open the design

- `rentwealth-full-erd.svg`: the complete connected vector ER diagram; zoom without losing text.
- `rentwealth-full-erd.png`: complete high-resolution image, every table and column.
- `rentwealth-erd-atlas.pdf`: readable module-by-module vector atlas, including every column.
- `rentwealth-full-erd.pdf`: complete zoomable poster.
- `rentwealth-full-erd.drawio`, `rentwealth.dbml`, `rentwealth-full-erd.mmd`: editable sources.
- `data-dictionary.html`: searchable column types, required/nullable fields, references, defaults and checks.
- `schema-manifest.json`: machine-readable canonical schema. There are 460 ordinary FK links plus four additional composite application/revision constraints. Eloquent exposes 920 relationships for the ordinary links; the four additional constraints reinforce those same relations.

The entire poster is intentionally large. Use the atlas to review or print columns; fitting the full poster onto one A4 page makes the text unreadable.

## Organisation and role structure

A user may belong to multiple workspaces. A workspace is an individual landlord, company or property-management agency. Platform staff roles are separate from workspace roles, and tenants are not staff memberships.

| Role template | Default scope | Responsibilities |
| --- | --- | --- |
| Workspace owner | All workspace properties | Landlord portfolio, teams, rent and settings |
| Agency administrator | All workspace properties | Agency portfolio and represented-owner operations |
| Property manager | Assigned properties | Units, leases, invoicing and maintenance |
| Accountant | Assigned properties | Payments, reconciliation, invoices and statements |
| Caretaker | Assigned properties | Property visibility and maintenance; no payment/score permissions |
| Represented owner viewer | Owned properties | Their buildings and owner statements, via a verified representative binding |

`permissions.domain` prevents workspace roles from receiving platform capabilities. `membership_roles.access_scope` is `all_properties`, `assigned_properties` or `owned_properties`. Role assignments and property grants have starts, expiry and revocation. An owner viewer additionally needs `property_owner_memberships` and an effective `property_ownerships` record for the requested property. Ownership does not create login privileges automatically. Multiple representatives and multiple owners are supported.

Pending staff invites retain their intended role, access scope, owner binding and property list. Tenant lease invitations are separate, expiring and hashed, and bind to a particular lease and tenant profile. Native mobile will use the same future authorization rules and APIs.

See `PERMISSIONS.md` and `role-templates.json` for exact capabilities. No permission allows a caretaker, accountant, landlord or general super admin to browse a tenant's portable score.

## Quick setup and independent authority review

Registration creates an authentication identity, empty draft workspace and owner membership. The trusted signup command selects the pilot's market defaults and calls `rw_bootstrap_workspace_roles` in the authenticated workspace context. This seeds six role templates and assigns the creator the workspace-owner role; it grants no platform privileges and performs no identity/property approval. Other property/unit details can be entered afterward.

1. The applicant creates an identity or property-authority application. A property case belongs to exactly one property and country and declares individual-owner, company-representative or authorised-manager capacity.
2. The applicant submits an immutable numbered evidence revision, with private document links and a digest. Identity documents and property references are encrypted/private references, not public URLs.
3. A separate authorised reviewer starts review, records independent checks, then requests information, rejects or approves with a reason. Self-review and reviewer impersonation are rejected. A company representative needs a representation check. A manager needs a current verified owner mandate for that property.
4. More information creates a new revision; the original evidence and state history remain. Submitted facts cannot be edited silently. Approved applications can expire or be revoked through a recorded decision.
5. `rw_property_authorized` derives activation from an approved applicant-identity case, approved property case, current decisions, expiry and any management mandate. There are no mutable organization/property `verified` flags used for activation. Approving building A does not approve building B.
6. Issuing or newly accepting a lease invitation requires property authority. Starting checkout additionally requires a verified merchant, an approved country/currency/channel, current property payout routing and verified beneficiary, with no collection block. The initial provider catalog is Paystack; no country is assumed universally supported.

No automated government registry or KYC integration is included in this database package. A document upload is evidence for independent country-specific review; it is not proof by itself. Store private uploads through a secured application service with scanning, access checks and retention controls.

## Rent, currencies, moves and cash conservation

All amounts are signed/unsigned **integer minor units** with currency checks, never floating-point values. KES 35,000 is 3,500,000 minor units. Currency exponents are reference data, including zero- and three-decimal currencies. No FX conversion or mixed-currency balance is implied. Merchant/channel enablement is a reviewed market capability, not a country dropdown.

Leases bind to a property; assignments bind to a unit in that property and currency. Effective-dated terms, half-open occupancy intervals and transfer quotes preserve 1BR-to-2BR upgrades, old bills and the same portable tenant identity. Existing exclusion constraints prevent overlapping occupancy, accepted terms, asking rents, tenant-party periods and duplicate owner periods. Ownership shares cannot exceed 100%.

A payment intention and its exact obligation targets do not count as cash. Only server-verified provider payments and valid allocation entries reduce balances. Targets must match tenant, property, invoice and currency and cannot exceed the requested portion. Duplicate provider references, over-allocation, over-refund and unbalanced posted journals are rejected. Corrections are append-only releases, reversals, adjustments and replacement evidence. SaaS subscription payments are separate from rent funds.

Current verified payout destinations cannot be silently edited. A destination change creates a new account/version and review before activating a new route. Received historical payments can still be reconciled even when new checkout is blocked.

## Score tracking and privacy

The score is an **illustrative RentWealth rent-behaviour indicator**, not a credit bureau score or a loan approval. Policy versions, rules, source obligations, allocation evidence, monthly cycles, recalculation runs, ordered events and snapshots remain auditable.

The retained draft policy starts at 500, bounded 300–850. One closed month receives one outcome: full on-time +25, an agreed plan met +15, agreed grace +10, late −15 or carried arrears −30. Late and arrears penalties do not stack. Portion count does not manufacture rewards; non-rent charges are excluded. External lender-funded rent remains a funding-provenance flag with no positive reward by default; there is no lending product in RentWealth.

A verified tenant identity survives a unit move and links workspace-local tenant profiles. Current months remain provisional. Administrative/provider payment blocks are recorded with property and time boundaries. An overlapping blocked month cannot finalize a punitive/reward outcome: it must be excluded or reviewed. `credit_cycle_exclusions` retains the supporting block links, and excluded months have no outcome award. Revocation preserves historical receipts and score evidence.

Tenants can obtain immutable report snapshots and explicitly consent to a named recipient/purpose/scope. Recipients do not need lender accounts. Shares store a token hash, expiry and revocation; consent and share subject/recipient must match. Hosted access stops on expiry/revocation/supersession. Previously downloaded copies cannot be recalled. The API must hash cryptographically random tokens, bind authenticated recipient access where required, reauthorize every download and record allowed/denied access.

General super admin and ownership reviewers have no personal-score SELECT privilege through their database service role. A designated credit reviewer requires a matching dispute/fraud case, an independently approved subject-bound access grant, named scopes and expiry. Case closure and grant revocation stop access. Case-access logs store metadata rather than score values. No manual score-number editing exists.

**Removed:** loan applications, lender memberships/API clients, products, offers, underwriting, affordability assessments, disbursements, repayments, partner lending fees and automatic bureau reporting. An external institution may assess a tenant's consented report outside RentWealth.

## Executable files and regeneration

Use a new empty database for this unreleased baseline. In order:

1. `01_schema.sql` — all tables, indexes, composite FKs and exclusions.
2. `02_invariants.sql` — financial, scoring, authority, privacy and bootstrap functions/triggers.
3. `03_views_and_access.sql` — separate service credentials, RLS and five derived balance/availability views.
4. `04_reference_seed.sql` — sample reference markets/currencies and a disabled draft score policy.
5. `05_role_templates.sql` — capability catalog and internal role templates, without creating staff users.

The migration/function owner is trusted and needs appropriate DDL/extension and RLS-bypass privileges. The HTTP/worker login must be a separate non-owner, NOBYPASSRLS role with only the appropriate service memberships. Never expose a migration login or database context setters to clients. SECURITY DEFINER helpers have fixed search paths; do not grant runtime CREATE access to the public schema.

Core property/lease/payment/invoice resources have row boundaries. Other commands, file access, exports and field-level API resources still need explicit actor/property/tenant authorization; this package is not a completed HTTP API or a penetration-tested application. Default roles do not replace policies on each endpoint. Read-only owner statements must be generated with the owner's property scope, not by returning raw workspace collections. Support access does not authorize score-case access.

Regenerate with `python3 build_schema.py`, `python3 build_runtime.py`, then the bundled-Python `render_erd.py` and `build_mermaid.py`. `model.py` plus `schema_revision.py` are the canonical table definitions; financial/R3 invariants and runtime policies are source-controlled SQL. The Laravel generator consumes the same model/SQL rather than maintaining a second schema.

## Verification and upgrades

`validation-report.json`, `credit-reference-checks.json`, `artifact-validation.json` and the Laravel package record actual scratch-database checks. SQL cases use synthetic fixtures and rollback. Migrations are checked through migrate → rollback → migrate, with independent SQL/model parity.

This revised initial schema is for fresh installations. **Do not run rewritten initial migrations on an existing deployed database.** See the Laravel `docs/UPGRADE-FROM-V1.md` for non-destructive forward-migration and data-mapping considerations. No client or production database was migrated by this work.

Private scoring jobs process each source workspace with a dedicated read-only service membership and transaction-local context. The private credit database role can aggregate immutable score facts across workspaces; the monthly finalization guard checks payment blocks across the same portable identity. That role is never assigned to ordinary platform administrators or tenants. Job handlers and durable access auditing remain host-application responsibilities.
