-- Lesson 1.5: Which role does the agent really use?
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Profit figures for two stores (invented)
CREATE TABLE NORTHWIND_SHOTS.SALES.REGION_PROFIT AS
SELECT $1 AS STORE, $2 AS PROFIT
FROM VALUES ('Oslo', 90000), ('Bergen', 64000);
-- Two roles for one person. Only finance may read the profit table
CREATE ROLE STORE_FLOOR;
CREATE ROLE REGION_FINANCE;
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE STORE_FLOOR TO USER IDENTIFIER($ME);
GRANT ROLE REGION_FINANCE TO USER IDENTIFIER($ME);
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE STORE_FLOOR;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE REGION_FINANCE;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE STORE_FLOOR;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE REGION_FINANCE;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.SALES TO ROLE STORE_FLOOR;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.SALES TO ROLE REGION_FINANCE;
GRANT SELECT ON TABLE NORTHWIND_SHOTS.SALES.REGION_PROFIT
  TO ROLE REGION_FINANCE;

-- ===== Step 1 =====
-- Marcus picks his store role. Finance comes along
USE ROLE STORE_FLOOR;
USE SECONDARY ROLES REGION_FINANCE;
SELECT CURRENT_ROLE() AS PICKED, STORE, PROFIT
FROM NORTHWIND_SHOTS.SALES.REGION_PROFIT;

-- ===== Step 2 =====  This step ends in an error on purpose.
-- The same role, with no extra roles
USE SECONDARY ROLES NONE;
SELECT CURRENT_ROLE() AS PICKED, STORE, PROFIT
FROM NORTHWIND_SHOTS.SALES.REGION_PROFIT;

-- ===== Step 3 =====
-- He can still pick finance when he needs it
USE ROLE REGION_FINANCE;
SELECT CURRENT_ROLE() AS PICKED, STORE, PROFIT
FROM NORTHWIND_SHOTS.SALES.REGION_PROFIT;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Back to the admin role, then remove what this lesson made
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP TABLE IF EXISTS NORTHWIND_SHOTS.SALES.REGION_PROFIT;
DROP ROLE IF EXISTS STORE_FLOOR;
DROP ROLE IF EXISTS REGION_FINANCE;

-- ===== From the slide: The fix for Marcus =====
-- To read, not to run as it stands.
-- -- For every new session Marcus starts:
-- -- no extra roles come along
-- ALTER USER MARCUS
--   SET DEFAULT_SECONDARY_ROLES = ();

-- ===== From the slide: When a program asks =====
-- To read, not to run as it stands.
-- -- Sent by the program with each question
-- X-Snowflake-Role: STORE_FLOOR
-- 
-- -- Line missing? The user's default role is used
