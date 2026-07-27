-- =====================================================================
-- Hamilton Bike Share -- Operational and Management Reporting Queries
-- Microsoft SQL Server / T-SQL
--
-- 13 queries covering joins, subqueries, aggregation, set operations,
-- date functions, and computed columns. All were tested against the
-- sample data in Azure Data Studio. Run after schema.sql and
-- data/sample_data.sql.
-- =====================================================================

-- Query 1: Active Members with Current Plan
-- JOIN across three tables with WHERE filtering and ORDER BY. Identifies
-- all currently active members with their membership plan.
SELECT M.member_id, M.first_name, M.last_name, M.email,
       MP.plan_name, S.start_date, S.auto_renew
FROM MEMBER M
JOIN SUBSCRIPTION S ON M.member_id = S.member_id
JOIN MEMBERSHIP_PLAN MP ON S.plan_id = MP.plan_id
WHERE M.member_status = 'Active'
  AND S.subscription_status = 'Active'
ORDER BY M.last_name, M.first_name;

-- Query 2: Total Revenue by Payment Type
-- GROUP BY with SUM and COUNT. Breaks down revenue by transaction type.
SELECT payment_type,
       COUNT(*) AS num_transactions,
       SUM(amount) AS total_revenue
FROM PAYMENT
WHERE transaction_status = 'Completed'
GROUP BY payment_type
ORDER BY total_revenue DESC;

-- Query 3: Most Popular Start Hubs (Top 5)
-- JOIN, GROUP BY, ORDER BY, and SELECT TOP. Ranks the busiest start hubs.
SELECT TOP 5
       H.hub_id, H.hub_name, H.hub_type,
       COUNT(T.trip_id) AS total_trips
FROM HUB H
JOIN TRIP T ON H.hub_id = T.start_hub_id
GROUP BY H.hub_id, H.hub_name, H.hub_type
ORDER BY total_trips DESC;

-- Query 4: Average Trip Duration by Plan
-- Multiple JOINs with GROUP BY and AVG. Compares usage patterns by plan.
SELECT MP.plan_name,
       COUNT(T.trip_id) AS total_trips,
       AVG(T.duration_minutes) AS avg_duration_min,
       AVG(T.distance_km) AS avg_distance_km
FROM TRIP T
JOIN MEMBER M ON T.member_id = M.member_id
JOIN SUBSCRIPTION S ON M.member_id = S.member_id
JOIN MEMBERSHIP_PLAN MP ON S.plan_id = MP.plan_id
WHERE T.trip_status = 'Completed'
  AND S.subscription_status = 'Active'
GROUP BY MP.plan_name
ORDER BY total_trips DESC;

-- Query 5: Members with Unpaid Fines
-- JOIN, WHERE, GROUP BY with HAVING. Lists members with outstanding fines.
SELECT M.member_id, M.first_name, M.last_name, M.email,
       COUNT(F.fine_id) AS unpaid_fines,
       SUM(F.fine_amount) AS total_owed
FROM MEMBER M
JOIN FINE F ON M.member_id = F.member_id
WHERE F.fine_status = 'Unpaid'
GROUP BY M.member_id, M.first_name, M.last_name, M.email
HAVING SUM(F.fine_amount) > 0
ORDER BY total_owed DESC;

-- Query 6: Hub Utilization Report
-- LEFT JOIN, GROUP BY, and computed columns. Shows bikes present vs docks.
SELECT H.hub_id, H.hub_name, H.total_docks,
       COUNT(B.bike_id) AS bikes_present,
       H.total_docks - COUNT(B.bike_id) AS empty_docks
FROM HUB H
LEFT JOIN BIKE B ON H.hub_id = B.hub_id
WHERE H.is_active = 1
GROUP BY H.hub_id, H.hub_name, H.total_docks
ORDER BY empty_docks DESC;

-- Query 7: Members Who Never Took a Trip
-- Subquery with NOT IN. Identifies registered members with no trips.
SELECT member_id, first_name, last_name, email, registration_date
FROM MEMBER
WHERE member_id NOT IN (SELECT DISTINCT member_id FROM TRIP)
ORDER BY registration_date;

-- Query 8: Out-of-Hub Returns with Convenience Fees
-- JOIN with WHERE filtering on BIT columns. Lists out-of-hub returns and fees.
SELECT T.trip_id, M.first_name, M.last_name,
       T.start_time, T.duration_minutes,
       P.amount AS convenience_fee
FROM TRIP T
JOIN MEMBER M ON T.member_id = M.member_id
JOIN PAYMENT P ON T.trip_id = P.trip_id
WHERE T.is_out_of_hub_return = 1
  AND P.payment_type = 'Convenience Fee'
ORDER BY T.start_time;

-- Query 9: Monthly Revenue Report for 2025
-- Date functions (YEAR, MONTH) with GROUP BY. Monthly revenue breakdown.
SELECT YEAR(payment_date) AS pay_year,
       MONTH(payment_date) AS pay_month,
       COUNT(*) AS num_transactions,
       SUM(amount) AS monthly_revenue
FROM PAYMENT
WHERE transaction_status = 'Completed'
  AND YEAR(payment_date) = 2025
GROUP BY YEAR(payment_date), MONTH(payment_date)
ORDER BY pay_year, pay_month;

-- Query 10: Members Who Spent More Than Average
-- Nested subquery with HAVING and aggregate comparison.
SELECT M.member_id, M.first_name, M.last_name,
       SUM(P.amount) AS total_spent
FROM MEMBER M
JOIN PAYMENT P ON M.member_id = P.member_id
WHERE P.transaction_status = 'Completed'
GROUP BY M.member_id, M.first_name, M.last_name
HAVING SUM(P.amount) > (SELECT AVG(total) FROM
       (SELECT SUM(amount) AS total
        FROM PAYMENT
        WHERE transaction_status = 'Completed'
        GROUP BY member_id) AS avg_table)
ORDER BY total_spent DESC;

-- Query 11: Bike Fleet Status Summary
-- GROUP BY with COUNT and percentage calculation.
SELECT bike_status,
       COUNT(*) AS bike_count,
       CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM BIKE) AS NUMERIC(5,1)) AS percentage
FROM BIKE
GROUP BY bike_status
ORDER BY bike_count DESC;

-- Query 12: Guest Rides with Host Details
-- Multiple JOINs with string concatenation. Shows guest rides and hosts.
SELECT GR.guest_id,
       M.first_name + ' ' + M.last_name AS host_member,
       B.serial_number AS guest_bike,
       GR.start_time, GR.end_time, GR.cost
FROM GUEST_RIDE GR
JOIN MEMBER M ON GR.member_id = M.member_id
JOIN BIKE B ON GR.bike_id = B.bike_id
ORDER BY GR.start_time;

-- Query 13: Standard vs Electric Bike Count
-- UNION set operation. Compares fleet composition.
SELECT 'Standard' AS bike_type, COUNT(*) AS count
FROM STANDARD_BIKE
UNION
SELECT 'Electric' AS bike_type, COUNT(*) AS count
FROM ELECTRIC_BIKE;
