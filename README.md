# RentWealth client-pilot screens

A clickable Next.js screen set for the rent-first, one-month client pilot. It builds on your existing RentWealth demo and preserves its violet palette, grouped GitLab-style sidebar and reusable components.

## Open the prototype

The exported version needs no Node build:

```sh
python3 -m http.server 4178 --bind 127.0.0.1 --directory out
```

Open **http://127.0.0.1:4178/screens/** for the screen library, **/start/** for landlord setup, or **/?screen=tenant** for the tenant journey.

For development:

```sh
npm ci
npm run dev
npm run check
npm run build -- --webpack
```

The source uses Next.js and React for this prototype. Production screens can be implemented in Vue against the Laravel foundation. The web application and future mobile app will share the same versioned Laravel API. Signup creates the identity and basic workspace; property, unit, tenancy and collection-provider details are separate actions after registration. The original demo was inspected and left unchanged; this is a separate review copy.

## Client walkthrough

1. **Quick signup:** enter a name, email and password. No workspace name or property details are requested.
2. **Your dashboard:** signup opens a new empty workspace immediately; no sample buildings or tenants appear as your own.
3. **Set up later:** optional property, unit and tenant prompts can be dismissed and resumed from the sidebar.
4. **When ready:** add a property, then units and tenants using the existing workspace actions. Explore a sample workspace separately to preview rent collection.
5. **Collections overview:** review billed, collected, outstanding and overdue rent.
6. **Properties / units / residents:** explore mixed layouts, availability, tenants and leases.
7. **Rent ledger / payments / reconciliation:** inspect invoice balances and confirmed, pending or unmatched payments.
8. **Tenant view:** December rent is KES 35,000; two confirmed portions total KES 18,000; KES 17,000 remains.
9. **Pay a portion:** choose KES 10,000, review the KES 7,000 remaining balance, and continue to simulated checkout.
10. **Awaiting confirmation:** the balance remains unchanged until the preview confirmation is completed.
11. **Confirmed receipt:** the tenant sees KES 28,000 paid and KES 7,000 remaining. A demo receipt can be downloaded. Switching to Landlord view shows updated collections of KES 229,000.
12. **Other outcomes:** open “Preview other payment outcomes” in the amount dialog and choose Pending or Failed. Neither reduces the rent balance; Failed offers retry.

## Tenant invitation walkthrough

Open **/invite/?token=demo-b04**. The tenant sees their existing name/email, Acacia Heights, Unit B-04, the assigned rent and due date. New users enter just a password; existing users choose Sign in and accept. Acceptance goes straight to the assigned home's rent dashboard, with no property, workspace or tenant selection. The browser preview remembers that tenant context for return visits.

Landlord assignment now prepares a demo invitation link. Existing leases also have a **Prepare tenant invitation** action. No email is sent by the prototype. Newly created invitations require the same browser's fictional workspace data; the named sample invitation can be opened independently. The preview has expired/withdrawn/invalid states and does not fall back to a different tenant when an assignment is unavailable.

Production Laravel must verify the invited identity, resolve a hashed/expiring invitation, accept it atomically, and authorize lease access independently of URL parameters. Browser-only preview state is not authentication or server-side security. Passwords are not persisted. Web and future mobile clients use the same API behavior.

The four-week pilot scope is defined in **ONE-MONTH-PLAN.md**. It includes registration, invites, assignment, rent invoices, partial payments, receipts, reconciliation, rent scoring, loan applications and lender review/status tracking. The native phone app, live loan funding/servicing and wider market rollout follow later.

For an unused sample state, use Settings → Reset demo data. This review copy uses its own local-storage key, `rentwealth-pilot-screens-v1`, so it does not overwrite the existing demo's browser state.

## Scope and assumptions

- Rent collection in portions remains central. Rent scoring and loan applications with lender review/status tracking are included in the web MVP; the native phone app comes later.
- Kenya/KES/M-Pesa is the illustrated collection journey. Country/currency configuration anticipates expansion; it does not promise payment support in every market.
- Paystack is the planned provider. No SDK/API, phone prompt, real payment, settlement or reminder delivery is connected.
- Signup is a prototype interaction: it creates an empty browser-local workspace and immediately opens its dashboard. No real authentication account or invitation is created. Passwords and email addresses are not persisted; only a display name and workspace data are saved. Real identity/authentication will be implemented by the shared Laravel API.
- Tenant/Landlord switching is a demo control, not authentication. Browser-local data is fictional and fixed to 8 December 2026. Role permissions, authorization and tenancy isolation must be implemented in Laravel.
- Existing older arrears are listed separately from the current month's balance. “Unapplied payments” means confirmed lease cash not yet allocated, not a loan or credit score.
- Payment status controls are deliberately separated in a collapsed preview panel. The live application would use verified provider callbacks, not user-selected payment results.

Mobbin's MCP search returned a paid-plan restriction, so no Mobbin screen was retrieved, reproduced, saved or used as a reference. The delivered designs are based on your existing prototype and our agreed pilot requirements.

## Screens and exports

- `output/playwright/00-*.png` through `41-*.png`: 42 full-size images, including the library, rent payments, scoring, loan application/review states and mobile views.
- `output/pdf/RentWealth-Client-Pilot-Screens.pdf`: a presentation atlas, one screen per page, with titles and captions.
- `output/playwright/screen-validation.json`: desktop overflow, input-label and browser-error checks.
- `output/playwright/interaction-validation.json`: 18 payment, focus, balance and mobile checks.
- `output/playwright/onboarding-validation.json`: signup, empty-workspace, deferred-setup and credential-storage checks.
- `output/playwright/tenant-invite-validation.json`: invite acceptance, assigned-home routing, returning users and unavailable-invite checks.
- `output/playwright/pagination-loans-validation.json`: table pagination, mobile layouts and the application/review/offer/acceptance flow.
- `output/credit-domain-validation.json`: score policy, evidence, consent, snapshots and application transition checks.
- `ONE-MONTH-PLAN.md`: four-week scope, delivery sequence and acceptance criteria.
- `DESIGN-NOTES.md`: decisions and development boundaries.

The browser-export scripts in `tools/` are run through Playwright CLI `run-code --filename=...`; they are not production application code. Update their localhost URL if using a different port.

## Validation performed

The final production build and TypeScript checks passed. All 18 payment interaction checks, 12 registration/deferred-setup checks, 22 tenant invitation checks, 31 pagination/application browser checks and 33 score/application domain checks passed. Desktop screens were checked at 1440px and key tenant/landlord/setup screens at 390px, with no page-level horizontal overflow or unlabelled form inputs found. Screens were visually inspected; the tenant's mobile charges were changed to stacked cards so balances and payment actions remain visible.

Native dialogs support Escape and retain focus inside the modal across payment steps. Visible keyboard focus, status text and labelled fields are included. These checks are not a full accessibility audit, real-user usability study or provider integration test.

## Tables, rent score and loan applications

Every data table uses shared pagination with row counts, selectable page sizes, first/previous/numbered/next/last controls and reset on search/filter changes. The prototype slices browser data; production Laravel must paginate authorized database queries and return pagination metadata. Aggregates and CSV exports use the full filtered data, not just the visible page.

Tenant navigation now includes **My rent score** and **Loan applications**. The score follows the provided draft monthly rules, recomputed from simulated confirmed rent allocations, with non-rent charges excluded. It starts at 500, clamps to 300–850 and records one monthly outcome. Approved installments, configured grace, arrears and lender-funded payments are handled separately. The current month stays provisional; multiple portions do not generate multiple awards. The prototype's local calculation demonstrates the policy; authoritative calculation/versioning belongs in Laravel.

Loan applications require consent and capture a snapshot of the score and rent history. The screen library opens **Lender review** as a distinct sandbox role. Reviewers can start review, record an offer or decline; tenants can accept an offer or withdraw an active application. A status update never creates money or changes rent balances. No live lender, credit bureau, application API, disbursement or repayment service is connected. New applications are fictional browser-local data. See ONE-MONTH-PLAN.md for the agreed application/review scope.
