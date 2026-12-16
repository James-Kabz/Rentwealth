# Existing database upgrade considerations

R3 replaces an unreleased initial schema. No production migration was executed. Do not run `migrate:fresh`, rollback, regenerated create migrations or a blanket lending-table drop on an existing client database.

If the December 15 foundation has already been applied, inspect its actual migration history and make separate forward migrations. Compare against your installed schema and verified backups; this repository does not contain a backup of any client data.

1. Add the new RBAC scope/owner bindings, invitation property scopes, management agreements and versioned verification cases before switching read/command paths. Backfill staff scopes explicitly; an old role name must not silently become an all-properties role.
2. Existing owner-viewer portal memberships require verified `property_owner_memberships` mappings. Existing property grants become role-assignment/property grants. Where one person has multiple roles, an explicit mapping is needed; do not infer authority from email alone.
3. Existing `organization_verifications`/`property_verifications` and verified-status caches become historical evidence in new cases. They must not create fresh approved decisions without preserving reviewer, source, applicant, property and expiry. Re-review insufficient evidence. New activation derives from the cases; remove caches only after replacing their consumers.
4. Add and backfill lease `property_id` from dated assignments. Flag mixed-property or ambiguous legacy leases for review. Add intent property/capability/payout-route snapshots and exact targets; never turn an intention into paid cash.
5. Replace lender-bound consent with a tenant-owned recipient. Existing report shares need explicit subject/recipient/purpose mapping, expiry, token rotation and renewed consent where their scope changes. Preserve existing access/audit history privately.
6. Retire loan/lender/product/bureau APIs and stop collecting that data. Retain any real historical financial/legal records according to the approved retention process; archive or drop legacy tables only after a reviewed migration and reconciliation. R3 does not generate those tables for a fresh install.
7. Backfill collection-block and excluded-score-month evidence before recalculation. Keep the prior score ledger and publish replacement versions/correction events; do not rewrite historical scores silently.
8. Validate composite FKs, ownership totals, occupancy intervals, balances, RLS, actor/property/tenant negative tests, report access and rollback strategy in a restored staging copy before a deployment.

A deployable forward-upgrade script depends on the real applied schema and data. It is intentionally not guessed from a prototype or run as part of generating this fresh-install package.
