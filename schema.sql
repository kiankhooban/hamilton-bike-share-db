-- =====================================================================
-- Hamilton Bike Share -- Database Schema (DDL)
-- Microsoft SQL Server / T-SQL
--
-- 11 tables created in dependency order so that every FOREIGN KEY
-- references a table that already exists. Run this script first,
-- then data/sample_data.sql, then views.sql.
--
-- Design notes:
--   * BIKE is a supertype specialized into STANDARD_BIKE and
--     ELECTRIC_BIKE (disjoint IS-A, shared primary key).
--   * TRIP has two foreign keys into HUB (start_hub_id, end_hub_id).
--     end_hub_id is nullable to record out-of-hub returns.
--   * GUEST_RIDE is a weak entity with a composite primary key
--     (guest_id, member_id) and an identifying FK to MEMBER.
--   * CHECK constraints enforce domain rules (statuses, price >= 0,
--     coordinate ranges, battery 0-100, etc.).
-- =====================================================================

CREATE TABLE MEMBERSHIP_PLAN
(
  plan_id INT NOT NULL,
  plan_name VARCHAR(50) NOT NULL,
  price NUMERIC(10,2) NOT NULL,
  billing_cycle VARCHAR(20) NOT NULL,
  free_daily_minutes INT NOT NULL,
  overage_rate_per_min NUMERIC(5,2) NOT NULL,
  auto_renew_default  BIT NOT NULL,
  CONSTRAINT CHK_PRICE CHECK (price >= 0),
  CONSTRAINT CHK_OVERAGE CHECK (overage_rate_per_min >= 0),
  CONSTRAINT CHK_FREE_MIN CHECK (free_daily_minutes >= 0),
  CONSTRAINT CHK_BILLING CHECK (billing_cycle IN ('per_minute','monthly','6-months','annual')),
  PRIMARY KEY (plan_id)
);

CREATE TABLE MEMBER
(
  member_id INT IDENTITY(1,1) NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  date_of_birth DATE NOT NULL,
  registration_date DATE NOT NULL,
  account_balance NUMERIC(10,2) NOT NULL,
  member_status VARCHAR(20) NOT NULL,
  rfid_card_number VARCHAR(20),
  CONSTRAINT CHK_BALANCE CHECK (account_balance >= -1500.00),
  CONSTRAINT CHK_MBR_STATUS CHECK (member_status IN ('Active','Suspended','Inactive')),
  CONSTRAINT UQ_EMAIL UNIQUE (email),
  PRIMARY KEY (member_id)
);

CREATE TABLE HUB
(
  hub_id INT NOT NULL,
  hub_name VARCHAR(100) NOT NULL,
  latitude NUMERIC(9,6) NOT NULL,
  longitude NUMERIC(9,6) NOT NULL,
  address VARCHAR(200) NOT NULL,
  hub_type VARCHAR(20) NOT NULL,
  is_active BIT NOT NULL,
  total_docks          INT NOT NULL,
  CONSTRAINT CHK_HUB_TYPE CHECK (hub_type IN ('Destination','Feeder')),
  CONSTRAINT CHK_DOCKS CHECK (total_docks > 0),
  CONSTRAINT CHK_LAT CHECK (latitude BETWEEN -90 AND 90),
  CONSTRAINT CHK_LNG CHECK (longitude BETWEEN -180 AND 180),
  PRIMARY KEY (hub_id)
);

CREATE TABLE BIKE
(
  bike_id INT NOT NULL,
  serial_number VARCHAR(50) NOT NULL,
  bike_status VARCHAR(20) NOT NULL,
  date_added DATE NOT NULL,
  hub_id INT,
  CONSTRAINT CHK_BIKE_STATUS CHECK (bike_status IN ('Available','In Use','On Hold','Under Repair','Decommissioned')),
  CONSTRAINT UQ_SERIAL UNIQUE (serial_number),
  PRIMARY KEY (bike_id),
  FOREIGN KEY (hub_id) REFERENCES HUB(hub_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
);

CREATE TABLE STANDARD_BIKE
(
  bike_id INT NOT NULL,
  gear_count INT NOT NULL,
  CONSTRAINT CHK_GEARS CHECK (gear_count > 0),
  PRIMARY KEY (bike_id),
  FOREIGN KEY (bike_id) REFERENCES BIKE(bike_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE ELECTRIC_BIKE
(
  bike_id INT NOT NULL,
  battery_level INT NOT NULL,
  max_range_km NUMERIC(5,1) NOT NULL,
  CONSTRAINT CHK_BATTERY CHECK (battery_level BETWEEN 0 AND 100),
  CONSTRAINT CHK_RANGE CHECK (max_range_km > 0),
  PRIMARY KEY (bike_id),
  FOREIGN KEY (bike_id) REFERENCES BIKE(bike_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE TRIP
(
  trip_id INT IDENTITY(1,1) NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME,
  trip_status VARCHAR(20) NOT NULL,
  is_out_of_area BIT NOT NULL,
  is_out_of_hub_return BIT NOT NULL,
  duration_minutes NUMERIC(8,2),
  hub_return_credit NUMERIC(5,2) NOT NULL,
  distance_km NUMERIC(6,2),
  member_id INT NOT NULL,
  bike_id INT NOT NULL,
  start_hub_id INT NOT NULL,
  end_hub_id INT,
  CONSTRAINT CHK_TRIP_STATUS CHECK (trip_status IN ('Active','Completed','On Hold')),
  CONSTRAINT CHK_DURATION CHECK (duration_minutes >= 0),
  CONSTRAINT CHK_DISTANCE CHECK (distance_km >= 0),
  CONSTRAINT CHK_CREDIT CHECK (hub_return_credit >= 0),
  PRIMARY KEY (trip_id),
  FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (bike_id) REFERENCES BIKE(bike_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (start_hub_id) REFERENCES HUB(hub_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (end_hub_id) REFERENCES HUB(hub_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
);

CREATE TABLE SUBSCRIPTION
(
  subscription_id INT IDENTITY(1,1) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE,
  auto_renew BIT NOT NULL,
  subscription_status VARCHAR(20) NOT NULL,
  member_id INT NOT NULL,
  plan_id INT NOT NULL,
  CONSTRAINT CHK_SUB_STATUS CHECK (subscription_status IN ('Active','Expired','Cancelled')),
  PRIMARY KEY (subscription_id),
  FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (plan_id) REFERENCES MEMBERSHIP_PLAN(plan_id)
    ON DELETE NO ACTION
    ON UPDATE CASCADE
);

CREATE TABLE PAYMENT
(
  payment_id INT IDENTITY(1,1) NOT NULL,
  payment_date DATETIME NOT NULL,
  amount NUMERIC(10,2) NOT NULL,
  payment_type VARCHAR(30) NOT NULL,
  payment_method VARCHAR(30) NOT NULL,
  transaction_status VARCHAR(20) NOT NULL,
  member_id INT NOT NULL,
  trip_id INT,
  subscription_id INT,
  CONSTRAINT CHK_PAY_TYPE CHECK (payment_type IN ('Ride Fee','Subscription','Convenience Fee','Penalty','Credit')),
  CONSTRAINT CHK_PAY_METHOD CHECK (payment_method IN ('Credit Card','Visa Debit','Prepaid','Account Balance')),
  CONSTRAINT CHK_PAY_STATUS CHECK (transaction_status IN ('Completed','Pending','Failed','Refunded')),
  PRIMARY KEY (payment_id),
  FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (trip_id) REFERENCES TRIP(trip_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (subscription_id) REFERENCES SUBSCRIPTION(subscription_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
);

CREATE TABLE FINE
(
  fine_id INT IDENTITY(1,1) NOT NULL,
  fine_type VARCHAR(50) NOT NULL,
  fine_amount NUMERIC(10,2) NOT NULL,
  date_issued DATE NOT NULL,
  fine_status VARCHAR(20) NOT NULL,
  description  VARCHAR(500),
  member_id INT NOT NULL,
  trip_id INT,
  CONSTRAINT CHK_FINE_TYPE CHECK (fine_type IN ('Out of Area','Improper Lock','Lost Bike')),
  CONSTRAINT CHK_FINE_AMT CHECK (fine_amount > 0),
  CONSTRAINT CHK_FINE_STATUS CHECK (fine_status IN ('Unpaid','Paid','Waived')),
  PRIMARY KEY (fine_id),
  FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (trip_id) REFERENCES TRIP(trip_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
);

CREATE TABLE GUEST_RIDE
(
  guest_id INT NOT NULL,
  member_id INT NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME,
  cost NUMERIC(10,2),
  bike_id INT NOT NULL,
  trip_id INT NOT NULL,
  CONSTRAINT CHK_GUEST_COST CHECK (cost >= 0),
  PRIMARY KEY (guest_id, member_id),
  FOREIGN KEY (member_id) REFERENCES MEMBER(member_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (bike_id) REFERENCES BIKE(bike_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (trip_id) REFERENCES TRIP(trip_id)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
);
