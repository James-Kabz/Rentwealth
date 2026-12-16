# One-month MVP delivery scope

A one-month target is a tightly bounded pilot, with parallel product/engineering effort and early access to payment onboarding and client review. It is not a guarantee of provider or authority-check approval. Cashless rent portions are the main outcome. Score tracking and tenant-controlled reports are included; loan applications and lender decisions are outside the product.

## Week 1 — foundation and first property

Laravel auth/session APIs, organisations, scoped memberships/permissions, draft landlord onboarding, properties, mixed units and tenancy records. Build Vue signup, workspace shell and draft setup. Create property-authority applications, secure evidence metadata/storage, applicant status and reviewer queue. Define country-specific manual review requirements with the client.

## Week 2 — verification and rent ledger

Implement applicant resubmissions, reviewer reasons/checks, property-scoped decisions, audit trail, expiry/revocation and collection prerequisites. Add landlord/agency role boundaries. Tenant invitations bind the accepted identity to the correct lease/unit. Build rent invoices, portions, balances, allocation, receipts, plan deadlines and the move/upgrade history path.

## Week 3 — payments and score/report pipeline

Integrate the provider's supported Kenya payment channels and approved payout model. Verify server-side events idempotently, reconcile pending/unmatched/reversed payments and preserve the audit ledger. Test payout changes and paused collections. Score only eligible confirmed-rent evidence once per closed billing month, explain outcomes, exclude non-rent charges and platform-blocked periods. Deliver private report download, consent snapshots, expiry and revocation. No official bureau-score claim.

## Week 4 — operations and client acceptance

Complete super admin workspace operations and authority review, permission-negative tests, tenant/landlord reconciliation, webhook retry/replay tests, accessible responsive screens, backups, deployment and client acceptance. Exercise rejected/needs-info/revoked ownership cases, tenant moves, duplicate payment events, report access and payment-block score exclusions. Fix defects and hand over runbooks.

## Release gates

- Per-property authority approved; merchant/channel/currency and payout setup verified before collection.
- Ledger totals and portions reconcile. Pending/failed events do not reduce rent owed. Refund/reversal corrections propagate to score evidence.
- Tenant invitations and history remain bound to verified identity; organisation/property permissions apply at every API boundary.
- General super admin has no global personal-score access. Purpose-limited dispute/fraud review access must be separately authorised and audited before enabling it.
- A tenant can inspect/download their report, consent to a named-purpose share, and revoke hosted access. No loan submission or lender portal exists.
- Provider onboarding, secure evidence handling and required local review complete before real money. If integrations are not approved, demo capability remains visibly disabled rather than pretending to be live.

Native mobile comes after the web pilot and reuses the same versioned Laravel APIs. Broader currency/country rollout is capability-gated after the Kenya pilot; entering an arbitrary country is not sufficient to enable live collections there.
