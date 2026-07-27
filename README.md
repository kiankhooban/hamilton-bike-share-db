# Hamilton Bike Share -- Relational Database

A Microsoft SQL Server relational database modelling the operations of
[Hamilton Bike Share](https://hamiltonbikeshare.ca/), Hamilton, Ontario's
public bike-share system: members, tiered subscriptions, a standard/electric
bike fleet across docking hubs, trip tracking, payments, fines, and guest
rides. Built for EECS 3421 (Introduction to Database Systems) at York
University.

![Entity-Relationship diagram](docs/er-diagram.png)

---

## Overview

Hamilton Bike Share Inc. is a not-for-profit that runs the city's official
public bike-share network: over 1,000 Social Bicycles (SoBi) smart bikes
across 150+ hubs, with pay-as-you-go and subscription pricing and a social-
equity program for low-income riders.

This database supports the system's core operational functions:

- **Account and member management** with balances, status, and optional RFID
  cards.
- **Tiered subscriptions** (Pay As You Go, Monthly, Seasonal Supporter,
  McMaster U-Pass, McMaster Community) with full subscription history.
- **A bike fleet** modelled as a supertype/subtype (standard vs. electric)
  parked across destination and feeder hubs.
- **Trip tracking** with separate start and end hubs, out-of-hub and
  out-of-area flags, duration, distance, and hub-return credits.
- **Payments** for ride fees, subscriptions, convenience fees, penalties, and
  credits.
- **Fines** for policy violations with escalation.
- **Guest rides** for up to two guests per account holder.

It is a schema-and-data project (DDL, DML, queries, and views), not an
application. Real-time GPS, external payment gateways, and maintenance
workflows are intentionally out of scope.

## Features

- **Member management** -- unique accounts (unique email), balance, status
  (Active / Suspended / Inactive), optional RFID card, minimum-age modelling.
- **Tiered subscriptions** -- five membership plans, one active plan per
  member at a time, with historical (expired/cancelled) records preserved.
- **Bike and hub model** -- a `BIKE` supertype with disjoint `STANDARD_BIKE`
  (gear count) and `ELECTRIC_BIKE` (battery level, max range) subtypes; hubs
  typed as destination or feeder with dock capacity.
- **Trip tracking** -- dual foreign keys into `HUB` (`start_hub_id` mandatory,
  `end_hub_id` nullable) so an out-of-hub return is a `NULL` end hub; BIT flags
  for out-of-area and out-of-hub returns; hub-return credit.
- **Payments** -- linked to a member and optionally to a trip and/or a
  subscription, with CHECK-constrained payment types, methods, and statuses.
- **Fines** -- typed (Out of Area / Improper Lock / Lost Bike) with status and
  escalation, linked to a member and optionally a trip.
- **Guest rides** -- a weak entity with composite PK `(guest_id, member_id)`
  identifying it to the host member, always billed at the pay-as-you-go rate.

## Data Model

The conceptual ER model (above) and the logical relational schema below were
designed in ERDPlus and implemented in Microsoft SQL Server.

![Relational diagram](docs/relational-diagram.png)

Full design narrative -- requirements, business rules, relationship semantics,
and NULL rationale -- is in [`docs/DESIGN.md`](docs/DESIGN.md).

## Schema Overview

11 tables (`schema.sql`), created in dependency order:

| Table | Purpose | Notable constraints / design |
|---|---|---|
| `MEMBERSHIP_PLAN` | The five pricing tiers | `CHECK` on price, overage rate, free minutes, and billing cycle |
| `MEMBER` | Rider accounts | `IDENTITY` surrogate key, `UNIQUE(email)`, status CHECK, balance floor of -1500 |
| `HUB` | Docking stations | destination/feeder CHECK, latitude/longitude range CHECKs, positive dock count |
| `BIKE` | Fleet supertype | `UNIQUE(serial_number)`, status CHECK, nullable `hub_id` with `ON DELETE SET NULL` |
| `STANDARD_BIKE` | Standard subtype | shared PK / FK to `BIKE`, `ON DELETE CASCADE`, gear count > 0 |
| `ELECTRIC_BIKE` | Electric subtype | shared PK / FK to `BIKE`, battery 0-100, max range > 0 |
| `TRIP` | Ride events | dual FKs to `HUB` (`start_hub_id` NOT NULL, `end_hub_id` NULL), BIT flags, `IDENTITY` PK |
| `SUBSCRIPTION` | Member-to-plan links over time | FKs to `MEMBER` and `MEMBERSHIP_PLAN`, status CHECK, nullable `end_date` |
| `PAYMENT` | Financial transactions | FKs to `MEMBER` (required) plus optional `TRIP` and `SUBSCRIPTION` |
| `FINE` | Policy violations | type/status CHECKs, positive amount, member FK plus optional trip FK |
| `GUEST_RIDE` | Guest bikes on a host account | weak entity, composite PK `(guest_id, member_id)`, FKs to `MEMBER`, `BIKE`, `TRIP` |

Key design decisions:

- **Supertype/subtype for bikes.** `BIKE` holds the shared attributes; the two
  subtype tables share `bike_id` as both primary key and foreign key with
  `ON DELETE CASCADE`, enforcing disjoint specialization at the schema level.
- **Dual hub relationship on trips.** A trip references two hubs. Making
  `end_hub_id` nullable is what lets the model represent an out-of-hub return
  (rack lock) without a sentinel row, and it directly drives the $1.00
  convenience-fee rule.
- **Optional payment linkage.** `PAYMENT.trip_id` and
  `PAYMENT.subscription_id` are both nullable so the same table cleanly records
  trip-scoped charges (ride/convenience/penalty) and subscription-scoped
  charges without separate tables.
- **Referential-action strategy.** Ownership edges (`SUBSCRIPTION`, `PAYMENT`,
  `FINE`, `GUEST_RIDE` to `MEMBER`; subtypes to `BIKE`) cascade; historical/
  reference edges (trips to members/bikes/hubs) use `NO ACTION` to preserve
  history.

> A `RESERVATION` entity also appears in the ER and relational diagrams, and
> draft sample data exists for it, but the source report's DDL implemented 11
> tables and did not include a `CREATE TABLE RESERVATION` statement. To stay
> faithful to the source, this repo does not invent that DDL; the drafted
> RESERVATION inserts are preserved (commented out) in
> `data/sample_data.sql`.

## Sample Queries and Views

The repo includes 13 reporting queries (`queries/queries.sql`) and 3 views
(`views.sql`). A few examples:

Total revenue by transaction type:

```sql
SELECT payment_type,
       COUNT(*) AS num_transactions,
       SUM(amount) AS total_revenue
FROM PAYMENT
WHERE transaction_status = 'Completed'
GROUP BY payment_type
ORDER BY total_revenue DESC;
```

Top 5 busiest start hubs (rebalancing signal for operations):

```sql
SELECT TOP 5
       H.hub_id, H.hub_name, H.hub_type,
       COUNT(T.trip_id) AS total_trips
FROM HUB H
JOIN TRIP T ON H.hub_id = T.start_hub_id
GROUP BY H.hub_id, H.hub_name, H.hub_type
ORDER BY total_trips DESC;
```

Rider dashboard view (one of three role-based views):

```sql
CREATE VIEW vw_MemberDashboard AS
SELECT M.member_id, M.first_name, M.last_name,
       M.email, M.account_balance, M.member_status,
       MP.plan_name, S.subscription_status,
       COUNT(T.trip_id) AS total_trips
FROM MEMBER M
LEFT JOIN SUBSCRIPTION S ON M.member_id = S.member_id
    AND S.subscription_status = 'Active'
LEFT JOIN MEMBERSHIP_PLAN MP ON S.plan_id = MP.plan_id
LEFT JOIN TRIP T ON M.member_id = T.member_id
GROUP BY M.member_id, M.first_name, M.last_name,
         M.email, M.account_balance, M.member_status,
         MP.plan_name, S.subscription_status;
```

## How to Run

Requires Microsoft SQL Server (tested with Azure Data Studio / SQL Server
Management Studio). From a connected query window, run in order:

1. `schema.sql` -- creates the 11 tables and all constraints.
2. `data/sample_data.sql` -- loads the sample data.
3. `views.sql` -- creates the three reporting views.
4. `queries/queries.sql` -- optional: 13 example reporting queries.

The scripts assume you have already selected a target database
(e.g. `CREATE DATABASE HamiltonBikeShare; USE HamiltonBikeShare;`).

## Tech

- **Microsoft SQL Server** (T-SQL): `IDENTITY` surrogate keys, `BIT` flags,
  `CHECK` / `UNIQUE` / `FOREIGN KEY` constraints, `ON DELETE` / `ON UPDATE`
  referential actions, views.
- **ERDPlus** for the ER and relational diagrams.
- **Azure Data Studio** and **SQL Server Management Studio** for implementation
  and testing.

## What I Learned

- **Iterative modelling pays off.** The ER model went through several
  revisions; early entity-classification calls (strong vs. weak) had cascading
  effects on the relational schema, especially around composite keys and FK
  complexity. Simplifying some weak entities into strong entities materially
  reduced implementation complexity.
- **Order matters.** Table-creation order, insert order, and the reverse drop
  order all follow the FK dependency chain and have to be planned explicitly.
- **Constraints encode the business.** Real pricing, fine policies, guest-ride
  rules, and hub classification mapped directly onto CHECK constraints and
  referential actions, which made the design choices concrete instead of
  hypothetical.
- **Platform trade-offs.** SQL Server's `IDENTITY`, `CHECK` syntax, and strong
  referential-integrity enforcement were solid; the lack of a native `BOOLEAN`
  (using `BIT`), `IDENTITY` reset friction, and the CREATE VIEW-per-batch rule
  (`GO` separators) were the rough edges. PostgreSQL would be the more natural
  choice for a future web deployment.

## Attribution

Developed as a 5-person team project for EECS 3421 (Introduction to Database
Systems), Team 8, Section M, York University. This repository is maintained by
**Kian Khooban**.

## License

[MIT](LICENSE)
