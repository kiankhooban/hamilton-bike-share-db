-- =====================================================================
-- Hamilton Bike Share -- Database Views
-- Microsoft SQL Server / T-SQL
--
-- Three views map to the three external user groups identified in the
-- design (riders, operations staff, management). In MS SQL Server a
-- CREATE VIEW must be the only statement in its batch, so GO separators
-- are used between them. Run after schema.sql and sample_data.sql.
-- =====================================================================

-- View 1: Member Dashboard (for Riders)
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
GO

-- View 2: Hub Operations (for Staff)
CREATE VIEW vw_HubOperations AS
SELECT H.hub_id, H.hub_name, H.hub_type,
       H.total_docks, H.is_active,
       COUNT(B.bike_id) AS bikes_available,
       H.total_docks - COUNT(B.bike_id) AS open_docks
FROM HUB H
LEFT JOIN BIKE B ON H.hub_id = B.hub_id
    AND B.bike_status = 'Available'
GROUP BY H.hub_id, H.hub_name, H.hub_type,
         H.total_docks, H.is_active;
GO

-- View 3: Revenue Report (for Management)
CREATE VIEW vw_RevenueReport AS
SELECT YEAR(P.payment_date) AS pay_year,
       MONTH(P.payment_date) AS pay_month,
       P.payment_type,
       COUNT(*) AS transaction_count,
       SUM(P.amount) AS total_amount
FROM PAYMENT P
WHERE P.transaction_status = 'Completed'
GROUP BY YEAR(P.payment_date), MONTH(P.payment_date), P.payment_type;
GO
