# RentWealth pilot design decisions

## User problem and evidence

Landlords need to see rent arriving in portions without manually rebuilding each tenant's balance. Tenants need to see what they owe, choose an affordable portion and receive a clear verified-payment record. The one-month web MVP includes these tasks plus rent scoring and consented loan applications with lender review. Native mobile follows later.

The existing Next.js demo, the Laravel schema and the conversation supplied the requirements. No user interviews were conducted. We assume a desktop-led landlord workspace and a mobile-led tenant portal, with Kenya as the initial illustrated payment market.

## Direction

We considered a separate visual mockup board and a reusable interactive screen set. The interactive set lets the client verify the payment behavior rather than infer it from arrows. It also preserves the established palette and navigation instead of introducing another visual system.

The landlord keeps the grouped sidebar, tables and summary metrics. Tenant navigation prioritizes My rent and Payment history, followed by My rent score and Loan applications. The remaining balance is the main figure, followed by the payment action and monthly progress. Registration is one page with name, email and password. It opens an empty workspace immediately. Properties, units and tenants are optional follow-up tasks in the dashboard; they never block signup. A guided wizard with a skip link was considered, but the single form removes more upfront decisions and makes deferral explicit.

## Core payment journey

Choose a portion → review the amount and resulting balance → wait for confirmation → show a receipt and updated balance. Pending and failed outcomes preserve the balance. This distinction is essential: initiating checkout is not receiving money.

The preview simulates confirmation explicitly and labels all payments as demo transactions. A production Paystack checkout should replace this control while Laravel verifies webhooks, enforces idempotency, allocates funds and returns authoritative balances.

A portion paid through the invoice's payment action targets that selected charge. Unmatched collections can be allocated separately in Reconciliation. This prevents a current-month payment review promising a balance change that is instead applied to older invoices.

## Responsive and accessible behavior

The sidebar collapses into a mobile menu. Tenant charges become stacked cards at narrow widths so amounts and pay actions remain visible. Payment dialogs fit the mobile viewport and receive focus when their step changes. Labels, native required/min/max validation, visible focus rings, textual status badges and Escape dismissal support operation without relying on color alone.

## Evaluation

The screen set supports the main tasks, uses familiar property/rent language, keeps the payment action findable and explains incomplete payment states. The copy distinguishes observed balances from the consented lender review workflow and simulated provider activity. Development checks cover the build, types, labels, overflow and actual balance behavior; client review and a full accessibility evaluation remain useful before production implementation.

## Tenant invitation and month-one scope

The landlord supplies the tenant identity, lease, unit and rent before sending an invitation. We chose a single password field over repeating name/email and property setup. The invited tenant enters the assigned home directly; returning users get a sign-in option for that same invitation. Mobile places the form first with a compact home summary so the primary action stays above the fold.

The accepted portal hides demo workspace/tenant pickers and does not substitute the first sample lease when a binding is missing. This is prototype routing behavior; production identity checks and authorization belong to the Laravel API. See ONE-MONTH-PLAN.md for the tightly scoped four-week target, assumptions and later features.

## Pagination and application scope

All table views paginate after their search/access filters. The shared control shows the visible range and total, page size, numbered and first/previous/next/last navigation. Page changes never alter financial aggregates or exported data. Filter changes return to the first page and shrinking datasets clamp the current page.

On narrow screens, loan rows become labelled cards so status and the application action stay visible. Review dialogs put decision controls before the collapsible status history. Accepted applications retain their offer amount and terms; consent and the shared report remain available in a disclosure panel.

Scoring and loan applications are part of month one. Loan applications and decisions are shown separately from cash disbursement: a score supports review, consent governs the shared report, and accepting an offer does not imply funding. The native app and live loan servicing remain later work.
