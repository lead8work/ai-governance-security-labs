-- Lesson 0.2: Build the Northwind Bikes practice company
-- Start here. Use your own practice account, never one from work.

-- ===== Step 1 =====
-- The company: one database, three schemas, one warehouse
USE ROLE ACCOUNTADMIN;
CREATE DATABASE NORTHWIND_SHOTS;
CREATE SCHEMA NORTHWIND_SHOTS.SALES;
CREATE SCHEMA NORTHWIND_SHOTS.GOVERNANCE;
CREATE SCHEMA NORTHWIND_SHOTS.AGENTS
  WITH MANAGED ACCESS;
CREATE WAREHOUSE IF NOT EXISTS AI_WH
  WAREHOUSE_SIZE = XSMALL
  AUTO_SUSPEND = 60;
USE WAREHOUSE AI_WH;

-- ===== Step 2 =====
-- Three bike reviews
CREATE TABLE NORTHWIND_SHOTS.SALES.REVIEWS AS
SELECT $1 AS REVIEW_ID, $2 AS BIKE, $3 AS REVIEW
FROM VALUES
 (1, 'City bike', 'Smooth ride to work, but '
  || 'the bell fell off in week two.'),
 (2, 'Trail bike', 'Best climb of my life. '
  || 'The brakes squeal when wet.'),
 (3, 'Cargo bike', 'Carries two kids and '
  || 'the shopping. Heavy to park.');

-- ===== Step 3 =====
-- Three riders, all invented
CREATE TABLE NORTHWIND_SHOTS.AGENTS.RIDERS AS
SELECT $1 AS RIDER_ID, $2 AS FULL_NAME,
  $3 AS PHONE, $4 AS EMAIL,
  $5 AS CITY, $6 AS BIKES
FROM VALUES
 (1, 'Mia Sample', '555-0101',
  'mia@example.com', 'Oslo', 2),
 (2, 'Leo Sample', '555-0102',
  'leo@example.com', 'Bergen', 1),
 (3, 'Ana Sample', '555-0103',
  'ana@example.com', 'Oslo', 3);

-- ===== Step 4 =====
-- Check: what do we have now?
SELECT TABLE_SCHEMA, TABLE_NAME, ROW_COUNT
FROM NORTHWIND_SHOTS.INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA <> 'INFORMATION_SCHEMA';
