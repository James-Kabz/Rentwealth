# RentWealth scoped authorization map

The authorization decision is actor + workspace + capability + property/owner scope + current membership/grant validity. A title or role name alone is insufficient. `rw_can_property` checks active user/membership, assigned role permission, assignment dates and the property scope. `PropertyPermissions` is the Laravel entry point for endpoint/job policies; it also checks that the actor matches the current workspace context.

| Capability | Owner / agency admin | Assigned manager | Assigned accountant | Assigned caretaker | Bound owner viewer |
| --- | --- | --- | --- | --- | --- |
| properties.view | Yes | Yes | Yes | Yes | Owned only |
| properties.manage | Yes | Yes | No | No | No |
| tenants.view | Yes | Yes | No | No | No |
| leases.manage | Yes | Yes | No | No | No |
| payments.view | Yes | Yes | Yes | No | No |
| payments.reconcile | Yes | No | Yes | No | No |
| invoices.manage | Yes | Yes | Yes | No | No |
| statements.view | Yes | Yes | Yes | No | Owned only |
| maintenance.manage | Yes | Yes | No | Yes | No |
| team.manage | Yes | No | No | No | No |
| settings.manage | Yes | No | No | No | No |
| payouts.manage | Yes | No | No | No | No |
| verification.submit | Yes | Yes, assigned property | No | No | No |
| Personal portable score | No | No | No | No | No |

Scope can be narrowed per assignment. Caretakers must use assigned properties; owner viewers must use an effective ownership and representative binding. Revoking a role/grant, ending an owner relationship or membership suspension removes access. A user can have different roles in different organizations. Staff invitation acceptance must copy only the intended scope, reject wrong-account/reused/expired tokens and recheck the issuer's authority before assignment; the HTTP acceptance command remains application work.

Platform roles use the same capability catalog in a separate `platform` domain: `super_admin`, `ownership_verifier`, `credit_reviewer` and `privacy_officer`. Super admin covers workspaces, ownership review and platform-role management; it does not imply credit-case read permission. The reviewer and independent authorizer for a credit case must be different admin identities. No wildcard Gate::before rule should turn super admin into a tenant-data bypass.

Tenants access their own assigned home and rent record via their authenticated portable identity and accepted lease, not a workspace staff role. They control report consent/shares. A recipient sees only the valid shared snapshot; no lender portal or decision capability exists.

Core database service roles are deployment credentials, not UI users. API callers must not choose database role names, actor IDs or organization context directly. Recheck scoped authorization for every list, filter count, export, download and mutation. Authorization helpers do not replace secure authentication, CSRF/session handling, queue context binding or audit persistence.
