# RentWealth project context

Updated: 16 December 2026. This is the portable project decision/state brief for continuing on another laptop or in a new chat. It is a summary, not a verbatim conversation export. The private conversation archive is kept outside this repository.

## Start here on the new laptop

Open the cloned **Rentwealth** repository itself as the project folder. Read this file, the root [README](../README.md), [prototype guide](PROTOTYPE.md), [delivery scope](DELIVERY-PLAN.md), [database guide](../RentWealth-database/README.md) and [Laravel guide](../RentWealthLaravel/README.md).

The current source state follows these checkpoints:

| Commit | Delivered |
| --- | --- |
| `0d6b54c` | Removed the lending prototype; added super admin, property-authority review and tenant-controlled reports |
| `8ef8f41` | Added the revised database, ER diagrams, Laravel migrations/models and authorization helpers |
| `0198a97` | Cleaned the shareable handoff, consolidated exports/validation, and verified fresh backend console startup |

This context file is added after those checkpoints. Use `git log` for subsequent changes. No application implementation task beyond the device/context transfer is currently in progress.

## Product and business decisions

- The final product and GitHub repository name is **RentWealth / Rentwealth**. Earlier discussion used RentFlow and the repository was originally RentFlowDemo. Current branding and remote use RentWealth/Rentwealth.
- It is a multi-organization rental SaaS for individual landlords, property companies and agencies representing multiple owners.
- The main feature is cashless rent paid in portions. A tenant may contribute smaller amounts to one rent obligation until fully paid. Both landlord and tenant see the same confirmed ledger and remaining balance.
- Kenya is the initial client market, with international expansion intended. Country/currency support must be enabled explicitly through provider capabilities and local operational requirements. The design must accommodate markets such as Kenya, Nigeria and the UK without claiming one provider supports every country.
- **Paystack is the selected initial payment provider.** Stripe was considered earlier; it is not the current implementation decision. Provider adapters and country/currency/channel capabilities support future expansion.
- The client requested a one-month web MVP. Rent collection comes first; rent-score tracking and tenant-controlled reports remain in scope.
- The latest explicit scope correction is **score tracking and tenant-controlled reports only**. An earlier loan-application/lender-review experiment was removed. Loan applications, offers, decisions, underwriting, disbursements, repayments, lender accounts and bureau integrations are outside the current product. An external bank can assess a tenant-shared report outside RentWealth; adoption is not guaranteed.

## Delivered versus pending

| Part | Current state |
| --- | --- |
| Client presentation | Responsive Next.js clickable prototype, fictional records, browser-local state and simulated payments/evidence/review |
| Database | PostgreSQL 17+ fresh-install design, 126 tables, 1,354 columns, 464 FK constraints |
| Laravel | PHP 8.4+ / Laravel 12 foundation; 130 migrations, 126 business models, 920 Eloquent relationships, authorization/context helpers and tests |
| Production application | Authenticated APIs, Vue UI, worker handlers, real provider integration, secure uploads and operational deployment still require development |
| Native mobile | Later; reuse the versioned Laravel APIs |

The prototype is not connected to the Laravel package. A demo role picker is not authentication. No real money moves, registry is queried, email is sent or official credit bureau score is produced.

## Registration and property setup

Landlord signup must remain short: **name, email, password, then an empty draft workspace**. Property, unit and team setup comes afterward. A lengthy property/KYC wizard must not block initial registration.

A building can mix studios, 1BR, 2BR and other unit types. Tenants are assigned to a specific unit and lease. A 1BR-to-2BR upgrade/downgrade must preserve the portable tenant identity, old lease/assignment records, invoices, payments and score evidence. Dated terms and transfers govern new rent and prorations; historical bills are not overwritten.

Tenant signup is invitation-first. The landlord provides the identity, assigned house and lease details. A new tenant sets a password, accepts the invitation and goes directly to that home's rent dashboard. Existing tenants have a sign-in/acceptance path. The bound portal has no workspace or tenant picker, and invitation acceptance must not duplicate leases.

## Role hierarchy and permission scope

The intended hierarchy is super admin overseeing separate landlord/company/agency workspaces. A landlord may have several properties and caretakers/accountants. An agency may manage many properties for multiple owners.

| Workspace role | Default scope / responsibility |
| --- | --- |
| Workspace owner / landlord | All properties in their organization; portfolio, team, rent and settings |
| Agency administrator | Agency portfolio and represented-owner operations |
| Property manager | Assigned properties; units, tenants/leases, invoices and maintenance |
| Accountant | Assigned properties; payments, reconciliation, invoices and statements |
| Caretaker | Assigned properties; property visibility and maintenance, without finance/score rights |
| Represented property owner viewer | Their own properties/statements, with verified representative binding and effective ownership |

An actor can have different memberships/roles in different organizations. Scope is `all_properties`, `assigned_properties` or `owned_properties`; assignments/grants expire or can be revoked. Organization/currency composite FKs reinforce isolation. Ownership alone does not create portal access. The exact capability matrix is in [PERMISSIONS.md](../RentWealth-database/PERMISSIONS.md).

Platform roles are separate: `super_admin`, `ownership_verifier`, `credit_reviewer`, `privacy_officer`. General super admin/ownership review does not imply personal portable-score access. A separate dispute/fraud case needs a named credit reviewer, independent authorizer, subject, limited scopes, expiry/revocation and durable access audit. No manual score-number editing or global super-admin bypass.

Tenants access their own home, rent and score via authenticated identity and lease binding rather than staff membership. An external report recipient has no lender account or loan-decision workflow.

## Ownership and authority verification

Draft properties and units can be created before review. Before new tenant invitation/lease issue and collections, validate applicant identity and ownership or authority for the **specific property**. Agencies can be authorized managers; they need an owner mandate rather than personally owning the building.

- Identity and property-authority applications are separate.
- States cover draft, submitted, under review, needs information, approved, rejected, withdrawn, expired and revoked.
- Submitted evidence is immutable and versioned. More information creates a revision; earlier evidence, decisions, actor/reason and timestamps remain.
- A separate authorized reviewer records independent identity/company/property/mandate checks and a reason. No self-review or automatic approval merely because a file was uploaded.
- Approving property A does not approve newly added property B. Authority expires or can be revoked.
- Checkout additionally needs verified merchant/channel/country/currency and payout-beneficiary/route readiness. Verified payout destination changes require re-verification.
- Administrative verification/provider blocks preserve historical receipts/reconciliation and must not penalize the tenant's score.

The prototype uses synthetic evidence metadata and simulated checks. Secure document handling, country-specific independent review processes and provider onboarding are actual application/operations work.

## Rent, accounting and sample dashboard

All money in the production schema uses integer currency minor units, never floats. KES 35,000 is `3500000`; use the currency exponent, including zero-/three-decimal currencies. Keep currencies separate and do not invent FX conversion.

A payment intent and obligation targets are requests, not cash. Only verified confirmed provider evidence plus valid allocation reduces balances. Pending/failed results do not reduce rent. Duplicate events/references must be idempotent. Reversals, refunds, allocation releases and corrections preserve the financial audit trail. SaaS subscription funds are separate from landlord rent.

The canonical fictional tenant example is Amara Mwangi, Urban Living, Acacia Heights, unit B-04: monthly rent KES 35,000; two confirmed portions KES 10,000 + KES 8,000; KES 17,000 remains on the current rent charge. A further confirmed KES 10,000 leaves KES 7,000. Earlier arrears are a separate amount, not part of that current-month progress bar. Demo facts are anchored to 8 December 2026.

## Score policy and report privacy

The existing policy is an illustrative draft RentWealth rent-behaviour indicator: **baseline 500; floor 300; ceiling 850**. One completed tenant month receives one outcome:

| Outcome | Draft change |
| --- | --- |
| Paid in full on time | +25 |
| Approved installment plan met | +15 |
| Within explicitly agreed grace | +10 |
| Paid late | -15 |
| Arrears carried | -30 |
| Externally lender-funded rent | No positive reward by default |

Late/arrears penalties do not stack for the same outcome. Paying many portions does not multiply rewards. Only eligible confirmed-rent allocations count; utilities/deposits are excluded. Current months remain provisional. The fictional Amara seed score is 395 from its recorded history; preserve the calculation rather than displaying a fabricated favourable score.

Policy versions, monthly inputs, ordered events, recalculation runs and immutable snapshots retain an explanation. Portable identity survives moves and workspace-local tenant records. Administrative payment blocks require exclusion/review, including blocks in another source workspace for the same tenant/month. Private scoring-service credentials are separate from ordinary platform roles.

Tenants download their report or explicitly consent to an immutable snapshot for a named recipient and purpose. Shares have hashed tokens, expiry and revocation; subject, recipient and consent must match. Hosted revocation cannot recall downloaded copies. The current prototype demonstrates CSV download and 1/7/30-day browser-local shares. Production needs secure APIs and durable allowed/denied access logs. No official bureau recognition or bank approval is claimed.

## Repository and client material

- `app/`, root `package.json`: Next.js prototype; existing violet grouped sidebar, inspired by GitLab. Preserve consistent accessible responsive forms, dialogs and pagination.
- `RentWealthLaravel/`: migrations, executable SQL copies, models, context/permission helpers, composer lock and standalone tests. Helpers still need integration with HTTP/job authentication and policies.
- `RentWealth-database/`: canonical `model.py` + `schema_revision.py`, SQL, permissions, dictionary, generators, ER sources and SQL tests.
- `docs/`: prototype/design/delivery guides and consolidated prototype validation.
- `output/current/`: one canonical set of 30 client images; manifest is `output/current-screens.json`.
- `output/pdf/RentWealth-Client-Pilot-Screens.pdf`: current 30-page client screen atlas.
- `RentWealth-database/rentwealth-erd-atlas.pdf`: readable 26-page full-column ER atlas; best first file for a reviewer.
- `RentWealth-database/rentwealth-full-erd.svg`: complete connected ER diagram in one zoomable browser view; PNG, poster PDF, DBML, Mermaid and draw.io are also present.

All actual tables use pagination (10/25/50 with counts and page controls). Client workflow diagrams should have clear start/decision triggers, continuous numbered steps, readable arrow labels and actor responsibilities. A lender shown in a workflow is an external report recipient, not a product role with application screens.

Current demo: <https://rentwealth-pilot.vercel.app/screens/>. Repository: <https://github.com/James-Kabz/Rentwealth>. Vercel project: `rentwealth`; root Next.js is the deployed surface. Backend/schema directories are excluded from Vercel CLI uploads. The ignored local `.vercel` link and service sign-ins must be configured again on another laptop.

## Recorded validation and migration boundary

Recorded before the device transfer: 131 prototype checks (42 domain, 37 verification/report browser, 18 payment flow, 12 landlord onboarding, 22 tenant invitation), 85 SQL checks, 21 Laravel checks and 275 PHP syntax checks. The full migration rollback/remigration and independent SQL/model parity passed on isolated PostgreSQL 17.11. Clean backend console startup and 30-page screen-atlas regeneration were also checked. These results do not mean the missing APIs/integrations are implemented.

The canonical schema is a fresh-install unreleased baseline. Existing deployed databases need reviewed forward migrations, not rewritten create migrations or `migrate:fresh`. Read [upgrade notes](../RentWealthLaravel/docs/UPGRADE-FROM-V1.md). Prior validation scratch servers are stopped; source work does not depend on an old `/tmp` server or absolute path from the previous laptop.

## New laptop setup

```sh
git clone https://github.com/James-Kabz/Rentwealth.git
cd Rentwealth
git config user.name "James-Kabz"
git config user.email "146638563+James-Kabz@users.noreply.github.com"
npm ci
npm run check
npm run build
python3 -m http.server 4182 --bind 127.0.0.1 --directory out
```

For Laravel, install PHP 8.4+, Composer and PostgreSQL 17+, then follow its README. Use the lockfiles. Install document/diagram-export dependencies only when regenerating those artifacts. The supplied Laravel console is a foundation harness, not a completed API server. Some historical reference-test commands use Homebrew executable paths; adjust those paths for the new OS if needed.

Authenticate GitHub and Vercel on the new device as appropriate. Commit identity must remain **James-Kabz**, using the repo-local noreply email above, rather than James-Njoro. Browser-local demo accounts, shares, invitations and local databases do not travel through Git; a new browser starts with the fictional seed. Secrets, real `.env` files, browser sessions and service credentials are not part of the repository or transcript archive.

## Next implementation priorities

Once the user chooses the next build task, follow the one-month delivery cut: authentication and scoped APIs; property/team/authority review; bound tenant invitations and rent ledger; verified payment integration and reconciliation; score/exclusion workers and private reports; Vue screens and operational/client acceptance. Use the same APIs for the later native app.

Preserve the latest score-only scope, fast onboarding and tenant/property isolation. Treat old conversation proposals and diagrams as historical when they conflict with these confirmed decisions. A portable context file does not import an original chat into an app's sidebar; use the separate private transcript for history and the supported native chat handoff when available.
