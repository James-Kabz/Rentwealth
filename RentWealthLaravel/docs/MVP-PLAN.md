# Revised pilot implementation boundary

The database foundation includes rent collection, property/team scope, independent owner/manager verification and tenant-controlled rent scoring/reports. It excludes lending applications/decisions and bureau reporting.

For the one-month web pilot, build Laravel authentication/session APIs, property/team policies, short landlord signup, secure evidence submission/reviewer commands, scoped tenant invitations and the cashless rent ledger first. Then integrate supported Paystack channels with idempotent verified events, reconciliation and receipts. Implement eligible monthly score workers, exclusions/disputes and private expiring/revocable report delivery. Add Vue screens on the same versioned APIs; native mobile comes later.

Migrations/models are not those API handlers or workers. Secure authentication, upload quarantine/scanning, provider approval, country-specific independent checks, durable access auditing, retries/scheduling, operational monitoring and client acceptance remain application delivery work. No real registry, payment, lender or bureau is connected by this package.
