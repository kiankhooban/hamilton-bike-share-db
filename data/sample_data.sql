-- =====================================================================
-- Hamilton Bike Share -- Sample Data (DML)
-- Microsoft SQL Server / T-SQL
--
-- Run after schema.sql. INSERT statements are ordered so that every
-- foreign key references a row that already exists. The data set is
-- designed to exercise every business rule: multiple membership plans,
-- plan changes over time, out-of-hub returns, out-of-area penalties,
-- guest rides, and fine escalation.
--
-- All member names, emails, and phone numbers below are fictional
-- test data used purely to populate the schema.
-- =====================================================================

-- ---------- MEMBERSHIP_PLAN ----------
INSERT INTO MEMBERSHIP_PLAN VALUES
(1, 'Pay As You Go', 0.00, 'per_minute', 0, 0.15, 0);
INSERT INTO MEMBERSHIP_PLAN VALUES
(2, 'Monthly', 20.00, 'monthly', 90, 0.15, 1);
INSERT INTO MEMBERSHIP_PLAN VALUES
(3, 'Seasonal Supporter', 100.00, '6-months', 90, 0.15, 1);
INSERT INTO MEMBERSHIP_PLAN VALUES
(4, 'McMaster U-Pass', 24.50, 'annual', 90, 0.15, 0);
INSERT INTO MEMBERSHIP_PLAN VALUES
(5, 'McMaster Community', 16.00, 'monthly', 90, 0.15, 1);

-- ---------- MEMBER ----------
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Sarah', 'Chen', 'sarah.chen@gmail.com', '905-555-0101', '1995-03-15', '2024-01-10', 25.50, 'Active', '10001');
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('James', 'Wilson', 'j.wilson@mcmaster.ca', '905-555-0102', '2003-07-22', '2024-02-01', 10.00, 'Active', NULL);
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Priya', 'Sharma', 'priya.sharma@outlook.com', NULL, '1988-11-30', '2024-03-05', 0.00, 'Active', '10003');
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Marcus', 'Brown', 'marcus.b@gmail.com', '905-555-0104', '2000-01-19', '2024-03-20', 15.75, 'Active', NULL);
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Emily', 'Taylor', 'emily.t@yahoo.com', '905-555-0105', '1992-06-08', '2024-04-01', 5.00, 'Suspended', '10005');
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('David', 'Kim', 'd.kim@mcmaster.ca', NULL, '2004-09-12', '2024-05-15', 10.00, 'Active', NULL);
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Fatima', 'Hassan', 'fatima.h@gmail.com', '905-555-0107', '1997-04-25', '2024-06-01', 42.00, 'Active', '10007');
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Alex', 'Nguyen', 'alex.n@hotmail.com', '905-555-0108', '2001-12-03', '2024-06-10', 0.00, 'Inactive', NULL);
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Olivia', 'Patel', 'olivia.p@gmail.com', '905-555-0109', '1990-08-17', '2024-07-01', 30.25, 'Active', '10009');
INSERT INTO MEMBER (first_name, last_name, email, phone, date_of_birth, registration_date, account_balance, member_status, rfid_card_number) VALUES
('Ryan', 'Murphy', 'ryan.m@mcmaster.ca', NULL, '2005-02-28', '2024-08-01', 10.00, 'Active', NULL);

-- ---------- HUB ----------
INSERT INTO HUB VALUES
(1, 'James St N at Cannon', 43.2600, -79.8690, '150 James St N, Hamilton', 'Destination', 1, 15);
INSERT INTO HUB VALUES
(2, 'Hess St at King', 43.2575, -79.8780, '20 Hess St S, Hamilton', 'Destination', 1, 12);
INSERT INTO HUB VALUES
(3, 'McMaster University', 43.2610, -79.9190, '1280 Main St W, Hamilton', 'Destination', 1, 20);
INSERT INTO HUB VALUES
(4, 'Locke St at Herkimer', 43.2530, -79.8840, '200 Locke St S, Hamilton', 'Feeder', 1, 8);
INSERT INTO HUB VALUES
(5, 'Ottawa St at Barton', 43.2520, -79.8300, '300 Ottawa St N, Hamilton', 'Feeder', 1, 10);
INSERT INTO HUB VALUES
(6, 'Dundurn at York', 43.2650, -79.8880, '55 Dundurn St N, Hamilton', 'Feeder', 1, 8);
INSERT INTO HUB VALUES
(7, 'Gore Park', 43.2565, -79.8680, '18 King St E, Hamilton', 'Destination', 1, 18);
INSERT INTO HUB VALUES
(8, 'Bayfront Park', 43.2710, -79.8720, '200 Harbour Front Dr, Hamilton', 'Destination', 0, 10);

-- ---------- BIKE ----------
INSERT INTO BIKE VALUES (101, 'SB-HAM-0101', 'Available', '2022-06-01', 1);
INSERT INTO BIKE VALUES (102, 'SB-HAM-0102', 'Available', '2022-06-01', 1);
INSERT INTO BIKE VALUES (103, 'SB-HAM-0103', 'In Use', '2022-06-15', NULL);
INSERT INTO BIKE VALUES (104, 'SB-HAM-0104', 'Available', '2022-07-01', 2);
INSERT INTO BIKE VALUES (105, 'SB-HAM-0105', 'Under Repair', '2022-07-01', 3);
INSERT INTO BIKE VALUES (106, 'SB-HAM-0106', 'Available', '2023-01-10', 3);
INSERT INTO BIKE VALUES (107, 'SB-HAM-0107', 'Available', '2023-01-10', 4);
INSERT INTO BIKE VALUES (108, 'SB-HAM-0108', 'In Use', '2023-03-01', NULL);
INSERT INTO BIKE VALUES (109, 'SB-HAM-0109', 'Available', '2023-05-01', 5);
INSERT INTO BIKE VALUES (110, 'SB-HAM-0110', 'Decommissioned', '2022-06-01', NULL);

-- ---------- STANDARD_BIKE (subtype) ----------
INSERT INTO STANDARD_BIKE VALUES (101, 7);
INSERT INTO STANDARD_BIKE VALUES (102, 7);
INSERT INTO STANDARD_BIKE VALUES (103, 7);
INSERT INTO STANDARD_BIKE VALUES (104, 3);
INSERT INTO STANDARD_BIKE VALUES (105, 7);
INSERT INTO STANDARD_BIKE VALUES (106, 3);
INSERT INTO STANDARD_BIKE VALUES (107, 7);
INSERT INTO STANDARD_BIKE VALUES (109, 7);

-- ---------- ELECTRIC_BIKE (subtype) ----------
INSERT INTO ELECTRIC_BIKE VALUES (108, 85, 40.0);
INSERT INTO ELECTRIC_BIKE VALUES (110, 0, 35.0);

-- ---------- TRIP ----------
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-01-15 08:30:00', '2025-01-15 08:55:00', 'Completed', 0, 0, 25.00, 0.00, 3.20, 1, 101, 1, 3);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-01-15 09:00:00', '2025-01-15 09:45:00', 'Completed', 0, 0, 45.00, 0.00, 5.10, 2, 104, 3, 7);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-01-16 12:00:00', '2025-01-16 12:20:00', 'Completed', 0, 1, 20.00, 0.00, 2.50, 3, 102, 2, NULL);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-01-17 17:00:00', '2025-01-17 17:30:00', 'Completed', 0, 0, 30.00, 0.75, 4.00, 4, 106, 5, 7);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-01-18 10:00:00', '2025-01-18 11:35:00', 'Completed', 0, 0, 95.00, 0.00, 8.50, 1, 103, 7, 4);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-01-19 14:00:00', '2025-01-19 14:10:00', 'Completed', 1, 0, 10.00, 0.00, 1.80, 5, 107, 4, 6);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-02-01 07:45:00', '2025-02-01 08:15:00', 'Completed', 0, 0, 30.00, 0.00, 3.80, 6, 106, 3, 1);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-02-02 16:00:00', '2025-02-02 16:50:00', 'Completed', 0, 0, 50.00, 0.00, 6.20, 7, 101, 1, 5);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-02-03 11:00:00', '2025-02-03 11:25:00', 'Completed', 0, 1, 25.00, 0.00, 2.90, 9, 109, 7, NULL);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-02-05 09:30:00', '2025-02-05 10:00:00', 'Completed', 0, 0, 30.00, 0.00, 3.50, 4, 102, 2, 3);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-02-10 13:00:00', NULL, 'Active', 0, 0, NULL, 0.00, NULL, 1, 103, 1, NULL);
INSERT INTO TRIP (start_time, end_time, trip_status, is_out_of_area, is_out_of_hub_return, duration_minutes, hub_return_credit, distance_km, member_id, bike_id, start_hub_id, end_hub_id) VALUES
('2025-02-10 13:15:00', NULL, 'Active', 0, 0, NULL, 0.00, NULL, 7, 108, 7, NULL);

-- ---------- SUBSCRIPTION ----------
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-01-10', '2024-02-10', 0, 'Expired', 1, 1);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-02-10', NULL, 1, 'Active', 1, 2);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-02-01', NULL, 0, 'Active', 2, 4);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-03-05', NULL, 1, 'Active', 3, 3);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-03-20', NULL, 0, 'Active', 4, 1);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-04-01', '2024-07-01', 0, 'Cancelled', 5, 2);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-05-15', NULL, 0, 'Active', 6, 4);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-06-01', NULL, 1, 'Active', 7, 2);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-06-10', '2024-09-10', 0, 'Expired', 8, 1);
INSERT INTO SUBSCRIPTION (start_date, end_date, auto_renew, subscription_status, member_id, plan_id) VALUES
('2024-07-01', NULL, 1, 'Active', 9, 3);

-- ---------- PAYMENT ----------
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2024-02-10', 20.00, 'Subscription', 'Credit Card', 'Completed', 1, NULL, 2);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2024-03-05', 100.00, 'Subscription', 'Credit Card', 'Completed', 3, NULL, 4);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2024-04-01', 20.00, 'Subscription', 'Visa Debit', 'Completed', 5, NULL, 6);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2024-06-01', 20.00, 'Subscription', 'Credit Card', 'Completed', 7, NULL, 8);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2024-07-01', 100.00, 'Subscription', 'Credit Card', 'Completed', 9, NULL, 10);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-01-15', 3.75, 'Ride Fee', 'Account Balance', 'Completed', 1, 1, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-01-16', 3.00, 'Ride Fee', 'Account Balance', 'Completed', 3, 3, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-01-16', 1.00, 'Convenience Fee', 'Account Balance', 'Completed', 3, 3, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-01-17', 4.50, 'Ride Fee', 'Account Balance', 'Completed', 4, 4, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-01-18', 0.75, 'Ride Fee', 'Account Balance', 'Completed', 1, 5, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-01-19', 25.00, 'Penalty', 'Credit Card', 'Completed', 5, 6, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-02-02', 7.50, 'Ride Fee', 'Account Balance', 'Completed', 7, 8, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-02-03', 3.75, 'Ride Fee', 'Account Balance', 'Completed', 9, 9, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-02-03', 1.00, 'Convenience Fee', 'Account Balance', 'Completed', 9, 9, NULL);
INSERT INTO PAYMENT (payment_date, amount, payment_type, payment_method, transaction_status, member_id, trip_id, subscription_id) VALUES
('2025-02-05', 4.50, 'Ride Fee', 'Prepaid', 'Completed', 4, 10, NULL);

-- ---------- FINE ----------
INSERT INTO FINE (fine_type, fine_amount, date_issued, fine_status, description, member_id, trip_id) VALUES
('Out of Area', 25.00, '2025-01-19', 'Paid', 'Bike locked outside service area near Burlington', 5, 6);
INSERT INTO FINE (fine_type, fine_amount, date_issued, fine_status, description, member_id, trip_id) VALUES
('Improper Lock', 5.00, '2025-01-20', 'Unpaid', 'Bike locked only to itself, not to a fixed object', 5, NULL);
INSERT INTO FINE (fine_type, fine_amount, date_issued, fine_status, description, member_id, trip_id) VALUES
('Improper Lock', 10.00, '2025-02-01', 'Waived', 'Second offense improper locking - escalated fine', 8, NULL);

-- ---------- GUEST_RIDE ----------
INSERT INTO GUEST_RIDE VALUES
(1, 1, '2025-01-18 10:05:00', '2025-01-18 11:30:00', 12.75, 104, 5);
INSERT INTO GUEST_RIDE VALUES
(2, 1, '2025-01-18 10:05:00', '2025-01-18 11:25:00', 12.00, 107, 5);
INSERT INTO GUEST_RIDE VALUES
(1, 7, '2025-02-02 16:05:00', '2025-02-02 16:45:00', 6.00, 109, 8);

-- ---------- RESERVATION ----------
-- NOTE: The RESERVATION entity appears in the ER and relational diagrams
-- and the source report provided the INSERT statement below, but the
-- report's DDL section did not include a CREATE TABLE RESERVATION
-- statement (the final report states 11 tables were implemented). To
-- avoid fabricating schema that was not in the source, the CREATE TABLE
-- is intentionally omitted and these inserts are left commented out.
-- They will run once a RESERVATION table matching the relational diagram
-- (reservation_id PK, member_id FK, bike_id FK, reservation_time,
-- expiry_time, reservation_status) is defined.
--
-- INSERT INTO RESERVATION (member_id, bike_id, reservation_time, expiry_time, reservation_status) VALUES
-- (1, 101, '2025-01-15 08:20:00', '2025-01-15 08:30:00', 'Used'),
-- (2, 104, '2025-01-15 08:50:00', '2025-01-15 09:00:00', 'Used'),
-- (7, 101, '2025-02-02 15:50:00', '2025-02-02 16:00:00', 'Used'),
-- (4, 109, '2025-02-05 09:25:00', '2025-02-05 09:35:00', 'Expired'),
-- (1, 106, '2025-02-10 12:55:00', '2025-02-10 13:05:00', 'Active');
