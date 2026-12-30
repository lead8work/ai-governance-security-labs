-- Lesson 2.4: AI-written SQL without the damage
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- A copy of the reviews, so nothing real can get lost
USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE TABLE NORTHWIND_SHOTS.SALES.REVIEWS_COPY
  CLONE NORTHWIND_SHOTS.SALES.REVIEWS;

-- ===== Step 1 =====
-- A small warehouse that stops long queries
CREATE WAREHOUSE AI_SQL_WH
  WAREHOUSE_SIZE = XSMALL
  AUTO_SUSPEND = 60
  STATEMENT_TIMEOUT_IN_SECONDS = 10;

-- ===== Step 2 =====
-- A role that can read one table and change nothing
CREATE ROLE AI_READER;
GRANT USAGE ON WAREHOUSE AI_SQL_WH TO ROLE AI_READER;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE AI_READER;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.SALES TO ROLE AI_READER;
GRANT SELECT ON TABLE NORTHWIND_SHOTS.SALES.REVIEWS_COPY
  TO ROLE AI_READER;
-- Give yourself the role, so you can test it
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE AI_READER TO USER IDENTIFIER($ME);

-- ===== Step 3 =====
-- Reading works
USE ROLE AI_READER;
USE SECONDARY ROLES NONE;
USE WAREHOUSE AI_SQL_WH;
SELECT BIKE, REVIEW
FROM NORTHWIND_SHOTS.SALES.REVIEWS_COPY;

-- ===== Step 4 =====  This step ends in an error on purpose.
-- What if the AI writes a DELETE?
DELETE FROM NORTHWIND_SHOTS.SALES.REVIEWS_COPY;

-- ===== Step 5 =====
-- The same role, with the user's other roles on
USE SECONDARY ROLES ALL;
DELETE FROM NORTHWIND_SHOTS.SALES.REVIEWS_COPY;

-- ===== Step 6 =====  This step ends in an error on purpose.
-- The app asks for one hour
ALTER SESSION SET STATEMENT_TIMEOUT_IN_SECONDS = 3600;
-- A query that would run for a very long time
SELECT COUNT(*) AS N
FROM TABLE(GENERATOR(ROWCOUNT => 1000000)) A,
  TABLE(GENERATOR(ROWCOUNT => 1000000)) B
WHERE HASH(RANDOM()) = 1;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Back to the normal session settings
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
ALTER SESSION UNSET STATEMENT_TIMEOUT_IN_SECONDS;
-- Remove the practice objects
DROP TABLE IF EXISTS NORTHWIND_SHOTS.SALES.REVIEWS_COPY;
DROP ROLE IF EXISTS AI_READER;
DROP WAREHOUSE IF EXISTS AI_SQL_WH;

-- ===== From the slide: The fix: one user, one role =====
-- To read, not to run as it stands.
-- -- A user for the app, and for nothing else
-- CREATE USER REVIEWS_APP
--   TYPE = SERVICE
--   DEFAULT_ROLE = AI_READER
--   DEFAULT_WAREHOUSE = AI_SQL_WH
--   DEFAULT_SECONDARY_ROLES = ();
-- 
-- -- The only role we give it
-- GRANT ROLE AI_READER TO USER REVIEWS_APP;
