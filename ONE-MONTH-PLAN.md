# RentWealth - one-month web MVP

The agreed month-one web scope includes rent operations, rent scoring, loan applications, lender review and application-status tracking. The dedicated native phone app comes later and will use the same Laravel API. Live loan disbursement and repayment servicing are outside this release; the lender remains responsible for funding and servicing.

One month is an aggressive delivery target from the agreed kickoff. It assumes parallel backend/frontend development, QA and client review throughout, a fixed backlog, and email/payment credentials available in week 1. The database foundation and browser prototype are delivered; the production Laravel API, Vue application, real authentication and integrations still require implementation. This is a delivery plan, not a claim that the production MVP is already complete.

## Month-one scope

- Quick landlord signup followed by an empty workspace; optional property/unit/tenant setup afterward.
- Invite-based tenant access directly to the assigned unit, lease and rent dashboard, with no repeated property/rent entry.
- Properties, mixed unit layouts, tenant assignments, basic leases, monthly invoices and rent balances.
- Cashless portions through the approved Paystack pilot channel, verified callbacks, idempotent allocations, receipts and basic reconciliation.
- Paginated tables with totals, page size, numbered/first/previous/next/last navigation and search/filter resets. The API must paginate queries before returning records, enforce access filters and order results consistently.
- A versioned RentWealth rent-behaviour score and explained monthly history. The draft model starts at 500, clamps to 300–850, and records one monthly outcome: on-time +25, approved plan met +15, agreed grace +10, late −15, or carried arrears −30. Late/arrears do not stack. Lender-funded rent does not create positive points. Current-month facts stay provisional until finalization.
- Tenant rent reports and consented loan applications: amount, requested period and purpose, with a frozen score/history snapshot.
- Lender application review and status history: submitted, reviewing, offered, accepted, declined or withdrawn. Score alone never approves a loan. Offers and accepted applications do not automatically credit rent or imply disbursement.
- Basic notifications/recovery, role and tenant/organization access boundaries, deployment, backups, monitoring and client UAT.

## Four-week sequence

| Week | Reviewable outcome |
|---|---|
| 1 | Shared Laravel API/authentication, short landlord signup, properties/units, tenant invitations/assignment and scoped access |
| 2 | Rent invoices, partial payments, verified Paystack events, receipts, balances, paginated API/UI lists and reconciliation |
| 3 | Server-side score evidence/events, tenant report and consent, loan submission, lender review/decision portal and status tracking |
| 4 | End-to-end rent/scoring/application checks, access/retry/error checks, client UAT, fixes, deployment and training |

Begin email and merchant onboarding immediately. Real collection launch depends on provider approval and credentials. Arrange lender participation and reviewer access early; a sandbox review demonstrates software behavior but is not a connected bank or live lending launch. If integration access or staffing is unavailable, revisit delivery commitments explicitly instead of silently removing scoring or applications.

## Later releases

Native mobile, live disbursement and repayment servicing, bureau integration, additional live collection markets, advanced deposit/transfer/proration automation, referral rewards, platform subscription billing and advanced reporting follow later. Country/currency support remains in the schema. Scoring and the application/review workflow are included in month one.

## Shared API responsibilities

Vue web and the future native app consume the same versioned Laravel API. Laravel owns authentication, verified invite acceptance, assignment authorization, invoice balances, payment verification, score policy/versioning, finalized monthly evidence, consent, application idempotency and append-only decision history. Frontends display authoritative responses; they cannot set payment success, score totals or lender decisions as an ordinary tenant.

Lenders see only applications and reports shared with their organization for the recorded purpose. Landlords do not gain blanket access to global tenant credit records. Invitation and tenant URLs never determine authorization. A tenant accepting an invitation must link to the correct existing identity/assignment without duplicating the lease or invoice.

## Acceptance scenarios

1. Signup and invite acceptance remain short; an invited tenant arrives at the exact assigned home.
2. For KES 35,000 rent, portions of 10,000 and 8,000 leave 17,000; another verified 10,000 leaves 7,000. Pending/failed attempts do not change the balance; duplicate callbacks cannot duplicate money.
3. All tables paginate correctly, filters reset the page, deleted/moved records cannot strand users on empty pages, and totals/exports use the entire filtered dataset.
4. Multiple timely portions produce one monthly score award. An unpaid month takes one arrears penalty, lender-funded payments cannot manufacture positive points, and policy bounds are enforced.
5. Loan submission requires consent and shares a snapshot. Repeated submission does not create duplicates. Lender review/offer/decline and tenant acceptance/withdrawal appear in status history.
6. Accepting an offer does not create a rent payment, disbursement or score reward. Funding and servicing remain outside this application's month-one workflow.
7. Authenticated tenant, landlord and lender access is enforced by Laravel, and the client accepts the deployed pilot against agreed scenarios.

The current browser prototype uses fictional data and simulated authentication, payments, scores and review decisions. No email, real loan application, lender notification or funds are sent. Production integrations and security are separate implementation work.
