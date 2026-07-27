# Design Document -- Hamilton Bike Share Database

This document captures the analysis and modelling behind the schema: the
business context, requirements, entity-relationship model, business rules,
relationship semantics, and the rationale for nullable columns. It is
distilled from the project's final report (sections 1 and 2).

---

## 1. Introduction and Preliminary Study

### 1.1 Background

Hamilton Bike Share Inc. is a not-for-profit organization that operates the
official public bike share system for the City of Hamilton, Ontario. It uses
Social Bicycles (SoBi) smart-bike technology featuring on-bike GPS tracking,
integrated locking, and wireless connectivity. The system runs over 1,000
smart bikes across more than 150 hub locations spanning roughly 25 square
kilometres. It is funded through user revenue, corporate sponsorships,
community donations, and City of Hamilton contributions, and also operates the
Everyone Rides Initiative, a social-equity program providing subsidized
memberships to low-income residents.

### 1.2 Business Objectives

Provide convenient, low-cost urban mobility that complements public transit,
reduces automobile dependency for short trips, and promotes active
transportation. Specific objectives:

- **Accessibility:** 24/7, year-round availability with multiple membership
  tiers, including subsidized options for low-income individuals and McMaster
  University students (U-Pass), plus pay-as-you-go for casual users.
- **Convenience:** one-way trips between any hubs, multi-modal commuting,
  pick-up and return at different locations.
- **Sustainability:** reduce congestion, free parking, lower emissions,
  encourage cycling for short-distance travel.
- **Financial viability:** a sustainable mix of rider revenue, sponsorships,
  city partnerships, and community fundraising.

### 1.3 Scope

**In scope:** user account management, membership and subscription management,
bike and hub management, trip tracking, payment processing, fine management,
and guest-ride support.

**Explicitly excluded:** real-time GPS tracking, external payment-gateway
integration, detailed maintenance workflows, advanced analytics dashboards,
and mobile-application development.

### 1.4 Functional Requirements (summary)

- **Member management:** store personal info (name, email, phone, DOB,
  registration date); unique account with a balance; optional RFID card;
  account status (active, suspended, inactive); minimum age 16.
- **Subscription management:** multiple plans; one active plan at a time with
  historical records maintained.
- **Bike and hub operations:** track bikes by serial number with status;
  classify bikes as standard/electric via a supertype/subtype structure;
  classify hubs as destination or feeder with recorded capacity; track the
  hub a bike currently sits at.
- **Trip management:** record start/end times, start hub, and (optional) end
  hub; flag out-of-hub returns ($1.00 convenience fee) and out-of-area returns
  ($25.00 recovery penalty); grant a $0.75 credit for returning an out-of-hub
  bike to a hub.
- **Payment processing:** record ride fees, subscription payments, convenience
  fees, penalties, and credits; link each payment to a member and optionally
  to a trip or subscription.
- **Fine management:** track fines for policy violations ($25 out-of-area,
  $5-15 improper locking, $1,500 lost/stolen); link each fine to a member and
  optionally to a trip.
- **Guest rides:** up to two additional bikes per account holder, billed at
  the pay-as-you-go rate regardless of the host's plan.

---

## 2. Database Modelling

### 2.1 External Views

- **Rider/Member view:** personal account info, current subscription, trip
  history, balance, outstanding fines.
- **Operations staff view:** bike fleet status, hub utilization, maintenance
  needs (emphasizes BIKE, HUB, TRIP).
- **Management/reporting view:** aggregate revenue by period, membership
  trends, popular routes and hubs, average trip durations, utilization rates.

### 2.2 Business Rules and Assumptions

**Membership**
- R1: A member must be at least 16 to register.
- R2: A member may have only one active subscription at any time.
- R3: Plans include Pay As You Go, Monthly ($20), Seasonal Supporter
  ($100 / 6 months), McMaster U-Pass ($24.50/yr), and McMaster Community
  ($16/mo).
- R4: The system accepts Visa, Mastercard, Visa debit, and prepaid cards.

**Trips**
- R5: Each trip must start from a hub. A trip may end at a hub (free), at a
  bike rack within the service area ($1.00 fee), or outside the service area
  ($25.00 penalty).
- R6: Returning an out-of-hub bike to a hub earns a $0.75 credit.
- R7: Riding beyond free daily minutes is billed at $0.15/minute.
- R8: A member may take up to 2 guests; guest rides are always at the
  pay-as-you-go rate.

**Bikes and hubs**
- R9: Each bike belongs to exactly one subtype: standard or electric (disjoint
  specialization).
- R10: Hubs are classified as destination or feeder, spaced roughly 300 m
  apart.

**Fines**
- R11: Improper-locking fines start at $5 and escalate to $15 with potential
  suspension.
- R12: Replacement value of a lost bike is $1,500.
- R13: Members can reserve a bike up to 10 minutes in advance; reservation
  time counts as ride time since the bike is unavailable to others; an unused
  reservation auto-expires after 10 minutes.

**Assumptions**
- A1: Each member is uniquely identified by email; member IDs are surrogate
  keys.
- A2: All monetary values are in Canadian dollars (CAD).
- A3: Real-time GPS is excluded; only start/end hub associations are recorded.
- A4: Maintenance workflows are excluded; bike status is a simplified
  indicator.

### 2.3 Entity Classification

| Entity | Type | Rationale |
|---|---|---|
| MEMBER | Strong | Exists independently with surrogate key (member_id) |
| MEMBERSHIP_PLAN | Strong | Predefined plans that exist independently |
| HUB | Strong | Physical locations that exist independently |
| BIKE | Supertype | Specialized into Standard and Electric subtypes (disjoint) |
| STANDARD_BIKE | Subtype | Disjoint specialization of BIKE |
| ELECTRIC_BIKE | Subtype | Disjoint specialization of BIKE |
| TRIP | Strong | Independent business event with its own identity |
| SUBSCRIPTION | Strong | Links MEMBER to MEMBERSHIP_PLAN with a surrogate key |
| PAYMENT | Strong | Financial transactions with independent identity |
| FINE | Strong | Policy violations with independent identity |
| GUEST_RIDE | Weak | Depends on MEMBER; composite PK (guest_id, member_id) |
| RESERVATION | Strong | Independent event tracking bike reservations (modelled in the ER/relational diagrams; see note below) |

> **Note on RESERVATION:** RESERVATION appears in the ER model and the
> relational diagram, and sample data was drafted for it. The final report
> implemented 11 tables and did not include a `CREATE TABLE RESERVATION`
> statement in its DDL, so this repository does not fabricate one. The drafted
> RESERVATION inserts are preserved (commented out) in
> `data/sample_data.sql`.

### 2.4 Relationship Explanations

- **Subscribes (MEMBER -> SUBSCRIPTION):** a member signs up for a plan. One
  member can have many subscriptions over time (e.g. Pay As You Go, later
  Monthly). When a member changes plans, the previous subscription is marked
  expired and a new record is created.
- **Governs (MEMBERSHIP_PLAN -> SUBSCRIPTION):** each subscription references
  one plan; a single plan can have many subscribers.
- **Takes (MEMBER -> TRIP):** a member initiates a ride; one member can take
  many trips, each tied to exactly one member.
- **Used_In (BIKE -> TRIP):** each trip uses exactly one bike; a bike is used
  in many trips over its lifetime.
- **Starts_At (HUB -> TRIP):** every trip begins at a hub; one hub starts many
  trips.
- **Ends_At (HUB -> TRIP):** a trip may end at a hub or at a regular bike rack
  outside any hub, which is why the end hub is optional. Together with
  Starts_At this creates a **dual relationship** between TRIP and HUB requiring
  two distinct foreign keys (`start_hub_id`, `end_hub_id`).
- **Stores (HUB -> BIKE):** a bike may be parked at a hub when idle; optional
  on both sides because a hub may be empty and a bike may be in use or locked
  out-of-hub.
- **Makes (MEMBER -> PAYMENT):** a member generates many payment records; each
  payment belongs to exactly one member.
- **Generates (TRIP -> PAYMENT):** a trip can generate one or more charges
  (e.g. ride fee plus convenience fee). Some payments are not tied to any trip
  (e.g. subscription charges).
- **Billed_Through (SUBSCRIPTION -> PAYMENT):** a subscription generates
  payment records; some payments are not tied to any subscription.
- **Incurs (MEMBER -> FINE):** a member may accumulate multiple fines; each
  fine is issued to exactly one member.
- **Results_In (TRIP -> FINE):** a trip can result in one or more fines; some
  fines are not tied to a specific trip (e.g. discovered during inspection).
- **Hosts (MEMBER -> GUEST_RIDE):** a member can host up to two guests per
  ride, billed to the host at the pay-as-you-go rate. This is an identifying
  relationship: a guest ride cannot exist without a host member, and
  `member_id` is part of the composite primary key.
- **Assigned_To (BIKE -> GUEST_RIDE):** each guest ride uses a separate bike;
  a bike is used in many guest rides over time.
- **Context_Of (TRIP -> GUEST_RIDE):** each guest ride occurs in the context
  of a host member's trip, sharing the same timeframe.
- **IS-A (BIKE -> STANDARD_BIKE / ELECTRIC_BIKE):** disjoint specialization;
  every bike belongs to exactly one subtype. Standard bikes have a gear count;
  electric bikes track battery level and maximum range.
- **Reserves (MEMBER -> RESERVATION):** a member can reserve a bike up to 10
  minutes before a ride; one member can make many reservations.
- **Reserved_For (BIKE -> RESERVATION):** each reservation is for one specific
  bike; while active, the bike is unavailable to other users.

### 2.5 Why Some Columns Allow NULL

- `MEMBER.phone`: only email is required at registration.
- `MEMBER.rfid_card_number`: most users unlock via the mobile app; only those
  who pick up a physical card have this value.
- `BIKE.hub_id`: a bike being ridden, locked out-of-hub, or decommissioned is
  not at any hub.
- `TRIP.end_time`: an in-progress trip has not ended; populated on lock.
- `TRIP.end_hub_id`: null indicates an out-of-hub return (triggers the $1.00
  convenience fee).
- `TRIP.duration_minutes`: computed at trip end; unknown while active.
- `TRIP.distance_km`: recorded at completion; may be unavailable.
- `SUBSCRIPTION.end_date`: an ongoing subscription has no end date until
  cancelled or expired.
- `PAYMENT.trip_id`: subscription payments have no trip context.
- `PAYMENT.subscription_id`: ride-related payments have no subscription
  context.
- `FINE.trip_id`: some fines are issued after the fact, unlinked to a trip.
- `FINE.description`: optional detail; type and amount are often sufficient.
- `GUEST_RIDE.end_time`: an in-progress guest ride has not ended.
- `GUEST_RIDE.cost`: computed at ride end (duration x $0.15/min); unknown
  while active.

---

## Diagrams

- Entity-Relationship model: [`er-diagram.png`](er-diagram.png)
- Relational (logical) schema: [`relational-diagram.png`](relational-diagram.png)

---

*Developed as a 5-person team project for EECS 3421 (Introduction to Database
Systems), Team 8, Section M, York University. The ER model and relational
schema were built with ERDPlus; implementation and testing used Microsoft SQL
Server with Azure Data Studio and SQL Server Management Studio.*
