# RentWealth client pilot

A responsive, interactive Next.js prototype of cashless rent in portions, property-authority verification, super admin review, and tenant-controlled rent scores and reports.

**Client walkthrough:** https://rentwealth-pilot.vercel.app/screens/
**GitHub:** https://github.com/James-Kabz/Rentwealth

## Database and Laravel foundation

The repository also contains the revised rent-first backend foundation: **126 tables, 1,354 columns, 464 foreign-key constraints, 130 Laravel migrations and 126 business models with 920 relationships**.

- [Database design and SQL](RentWealth-database/README.md), [permissions matrix](RentWealth-database/PERMISSIONS.md) and [data dictionary](RentWealth-database/data-dictionary.html).
- Full ER diagram: [SVG](RentWealth-database/rentwealth-full-erd.svg), [PNG](RentWealth-database/rentwealth-full-erd.png), [vector poster PDF](RentWealth-database/rentwealth-full-erd.pdf) and [26-page atlas](RentWealth-database/rentwealth-erd-atlas.pdf). Editable DBML, Mermaid and draw.io sources are included.
- [Laravel migrations, models and authorization helpers](RentWealthLaravel/README.md), [verification results](RentWealthLaravel/docs/verification.json) and [existing-installation upgrade notes](RentWealthLaravel/docs/UPGRADE-FROM-V1.md).

The foundation covers workspace/platform roles, assigned-property and represented-owner access, independent ownership/management verification, cashless rent portions, portable score history and tenant-controlled reports. Loan processing is excluded. Recorded validation: 85 SQL checks, 21 Laravel checks, 275 PHP lint checks, migration rollback/remigration and independent SQL/model schema parity.

This is a fresh-install database/model package. HTTP APIs, worker handlers, Vue integration and live services remain application work. The client prototype is still a browser-local demo. The backend and diagram directories are excluded from Vercel CLI uploads.

## Revised scope

Rent collection is the primary journey. Loan applications, lender accounts, offers, decisions, disbursement and repayments have been removed. Old `screen=loans` and `screen=lender-review` bookmarks resolve to the tenant rent-report screen. Existing historical loan demo storage is unused.

A bank or another recipient can assess a tenant's shared report outside RentWealth. The platform makes no credit decision and does not claim bureau recognition. The illustrative scoring policy needs validation before production.

## Walkthrough

1. `/start/`: register with name, email and password. No property wizard blocks access to the empty draft workspace. Prototype credentials are not saved.
2. Create draft properties and mixed-layout units whenever convenient.
3. Workspace → **Ownership & authority**: select a property, identify the applicant and country, choose owner/company/authorised manager, and attach the synthetic evidence pack. Managers must include an owner mandate. Save a draft or submit.
4. The **Demo role** picker → **Super admin view** → **Verification applications** shows a searchable, paginated queue. Start review with a reason. Request information or reject; the applicant can resubmit a new evidence version with history retained.
5. To approve, separately record independent identity, property-authority and (for managers) mandate checks. Approval applies to that property, not the landlord's entire portfolio. Self-review is rejected.
6. Approval enables tenant invitations. Configure a synthetic collection-account label in landlord Settings; a reviewer separately records merchant/channel/payout readiness. Changing account or method pauses checkout pending a new payout check. The approved application can update collection readiness with a recorded reason.
7. Assign a tenant to an approved property's unit. Their invitation opens a password-only acceptance journey and then the exact assigned home. The bound portal offers no workspace or tenant chooser.
8. A tenant pays all or part of KES 35,000 rent. Confirmed portions reduce the same landlord and tenant ledger balance; pending and failed results do not. Checkout, prompts and settlement are simulated.
9. **My rent score** explains one outcome per closed rent month. Portions do not create repeated rewards. Moves preserve same-tenant history within the workspace. Current-month outcomes remain provisional.
10. **My rent report** downloads a CSV or creates an explicitly consented snapshot for a named recipient and purpose, with a 1/7/30-day expiry. The tenant can revoke hosted access. Previously downloaded copies cannot be recalled.
11. Super admin can inspect platform workspaces, authority applications and the verification audit trail. Individual tenant scores and bulk score exports are absent. A future authorised score dispute/fraud review requires its own purpose-limited access case.

Approvals have a one-year demo expiry. Revocation blocks new invitations and checkout while preserving receipts, balances and history. The prototype does not issue a score penalty for an administrative payment block; production scoring needs explicit eligibility exclusions for any affected billing period.

## Demo entry points

| Entry | URL |
| --- | --- |
| Screen library | `/screens/` |
| Quick landlord signup | `/start/` |
| Draft dashboard | `/?screen=welcome` |
| Landlord authority applications | `/?screen=verification` |
| Super admin overview | `/?screen=admin` |
| Verification queue and review | `/?screen=admin-verifications` |
| Platform landlords/agencies | `/?screen=admin-workspaces` |
| Verification audit | `/?screen=admin-audit` |
| Collections overview | `/?screen=overview` |
| Tenant invitation | `/invite/?token=demo-b04` |
| Tenant rent home / portions | `/?screen=tenant` / `/?screen=pay` |
| Rent score / private reports | `/?screen=score` / `/?screen=rent-report` |
| Shared snapshot | `/report/?token=<opaque-demo-token>` |

## Honest prototype limits

- All people, evidence, properties and transactions are fictional. Never enter real ID documents, deeds, bank credentials or personal secrets.
- No registry, identity service, Paystack, email, lender or credit bureau is connected. Synthetic evidence is metadata, not a real upload.
- State lives in localStorage. New invitations, applications and share links work only in the same browser. They do not sync between a landlord and reviewer on separate devices. The role picker is a walkthrough control, not secure login or production authorisation. Local storage can be edited by the viewer.
- The sample portfolio has pre-approved, explicitly fictional authority/payout fixtures so the rent journey remains immediately usable. New accounts and properties are unverified by default.
- Kenya/KES is the demonstrated payment market. Country entry in an application does not enable payment support there. Additional markets need provider capability checks, currency-aware amounts, local authority checks and jurisdiction-specific scoring review.
- A tenant's cross-workspace/global identity, score disputes, automated job failures and real payment-block score exclusions require the planned Laravel API. This static demo is not their production implementation.

## Development and verification

```sh
npm ci
npm run check
npm run build
node tools/check-credit-domain.cjs
python3 -m http.server 4182 --bind 127.0.0.1 --directory out
```

Browser scripts in `tools/` are Playwright CLI `run-code` functions, not Playwright Test specs. Use `check-verification-reports.js` for the new journey, plus `check-onboarding.js`, `check-tenant-invite.js`, and `check-flow.js` for the rent-first regressions. They target port 4182. Their persisted output is under `output/`.

`tools/capture-current.js` exports the current screen set. `tools/export-pdf.py` builds the refreshed client screen atlas from `output/current-screens.json`. Earlier exports containing loan views have been retired.

## Implementation path

This repository is the Next.js client prototype. The production application remains Laravel + Vue, with versioned APIs shared by the future native app. Do not port localStorage role checks as security. Enforce scoped permissions, immutable payment allocation, idempotent provider verification, secure evidence storage, access auditing and report-token expiry/revocation on the API.
