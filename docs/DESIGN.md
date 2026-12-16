# RentWealth design decisions — revised pilot

The landlord needs to get started quickly while tenants must be protected from unauthorised property collection. The chosen flow keeps a three-field signup and makes verification a visible, per-property task inside the workspace. An up-front identity/property wizard would add friction; blanket account approval would miss newly added buildings and management mandates.

The existing violet grouped sidebar, cards, tables, dialogs, labels and pagination are reused. Landlord, tenant and super admin are separate demo views. Tenant acceptance remains bound to the invited house. The super admin navigation contains platform overview, workspaces, verification applications and audit only. It never lists personal rent scores.

Authority applications support draft, submission, review, needs-information, resubmission, approval, rejection and withdrawal. Revocation is a recorded reviewer action. Application evidence is synthetic metadata; independent review checkboxes are explicitly a simulation. Approval scopes to a property and expires. Collection readiness also binds to the reviewed account label and payment method.

The loan area is replaced by private rent reports: tenant-initiated CSV download and consented, expiring, revocable snapshot shares. The shared view has no tenant picker, workspace navigation or financial decision controls. Consent starts unchecked; no email is sent. Browser-local sharing limitations are visible.

New tables reuse pagination with 10/25/50 sizes, filtered counts and page reset. Controls have text labels and keyboard support; native modal focus/Escape behavior is preserved. New cards collapse to one column on narrow screens and tables scroll within their containers. Browser validation and screenshots are recorded in output. No user interviews or production security assessment are claimed.

Real authentication, document handling, authority registries, payment rails, country enablement, global tenant identity and score eligibility around platform blocks remain API work. The demo cannot establish ownership or bank acceptance of its illustrative score.
