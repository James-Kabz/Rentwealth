# RentWealth

Cashless rent in portions, with property management, ownership verification and tenant-controlled rent history.

**[Open the client walkthrough](https://rentwealth-pilot.vercel.app/screens/)**

This repository contains the current client prototype and the validated Laravel/PostgreSQL database foundation.

| Component | Included | Status |
| --- | --- | --- |
| Web prototype | Landlord, tenant and super admin screens; simulated rent payments, verification and reports | Clickable Next.js demo with fictional, browser-local data |
| Database foundation | 126 tables, 1,354 columns, 464 foreign-key constraints, full ER diagrams and scoped role design | Validated fresh-install schema |
| Laravel foundation | 130 migrations, 126 business models, 920 relationships and authorization helpers | Validated backend package |
| Production integration | Authenticated APIs, Vue application, workers, provider integration and secure uploads | Development work remains |

## Start here

- **Continue on another laptop or chat:** [project context and confirmed decisions](docs/PROJECT-CONTEXT.md).

- **Client presentation:** [30-screen atlas](output/pdf/RentWealth-Client-Pilot-Screens.pdf) and [screen images](output/current/).
- **Prototype:** [walkthrough and demo limitations](docs/PROTOTYPE.md).
- **Database:** [schema documentation](RentWealth-database/README.md), [permissions matrix](RentWealth-database/PERMISSIONS.md) and [data dictionary](RentWealth-database/data-dictionary.html).
- **Full ER diagram:** [SVG](RentWealth-database/rentwealth-full-erd.svg), [PNG](RentWealth-database/rentwealth-full-erd.png), [vector poster PDF](RentWealth-database/rentwealth-full-erd.pdf) and [readable atlas](RentWealth-database/rentwealth-erd-atlas.pdf). Editable DBML, Mermaid and draw.io sources are included in the same folder.
- **Backend:** [Laravel setup and model guide](RentWealthLaravel/README.md), [validation results](RentWealthLaravel/docs/verification.json) and [existing-installation upgrade notes](RentWealthLaravel/docs/UPGRADE-FROM-V1.md).
- **Project notes:** [design decisions](docs/DESIGN.md) and [one-month delivery scope](docs/DELIVERY-PLAN.md).

## Product scope

Landlords and agencies manage properties, mixed unit layouts, leases and scoped teams. Identity and property authority are reviewed separately before new invitations and collections. Tenants accept an invitation to their assigned home and pay all or part of their rent. Unit moves retain history.

RentWealth tracks an explained rent-behaviour score and tenant-controlled reports. Sharing requires consent and supports expiry/revocation. Loan applications, lending decisions and disbursements are outside the product. General super admin and ownership reviewers have no blanket personal-score access.

The demonstrated payment market is Kenya/KES with Paystack planned. The database supports currency-specific amounts and market capabilities; additional countries require explicit enablement. No live payment, registry or credit bureau is connected to the prototype. Native mobile is planned to reuse the future Laravel APIs.

## Run the web prototype

```sh
npm ci
npm run check
npm run build
python3 -m http.server 4182 --bind 127.0.0.1 --directory out
```

For the browser-check scripts, serve `out` on `127.0.0.1:4182` as described in the [prototype guide](docs/PROTOTYPE.md). The root application uses Next.js; the production stack is Laravel + Vue.

## Work with the backend

```sh
cd RentWealthLaravel
composer install
cp .env.example .env
```

Follow the [backend guide](RentWealthLaravel/README.md) to configure an empty PostgreSQL 17+ database, migrate and seed. Existing databases need reviewed forward migrations. Credentials, dependencies, build caches and diagnostic screenshots are excluded from Git. Backend/design directories are excluded from Vercel CLI uploads.

## Verification

Recorded results: **131 prototype checks, 85 SQL checks, 21 Laravel checks and 275 PHP syntax checks**. The migration rollback/remigration cycle and independent SQL/model schema comparison passed. See [prototype results](docs/validation/prototype/verification.json), [database results](RentWealth-database/validation-report.json) and [backend results](RentWealthLaravel/docs/verification.json).

The canonical client images are in `output/current/`, indexed by `output/current-screens.json`. `tools/capture-current.js` captures the route-based views; `tools/check-verification-reports.js` captures the three workflow-detail images. `tools/export-pdf.py` combines them into the client atlas. New diagnostics remain local under `output/playwright/`.
