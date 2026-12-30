-- Lesson 1.2: The locks you already own
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Two repair jobs with a phone number and a note (all invented)
CREATE TABLE NORTHWIND_SHOTS.SALES.REPAIR_JOBS AS
SELECT $1 AS JOB_ID, $2 AS PHONE, $3 AS NOTE
FROM VALUES
 (1, '555-0101', 'The bell fell off.'),
 (2, '555-0102', 'Brakes squeal. Call me on 555-0102.');
-- A role for the workshop, which you can switch to
CREATE ROLE WORKSHOP;
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE WORKSHOP TO USER IDENTIFIER($ME);
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE WORKSHOP;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE WORKSHOP;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.SALES TO ROLE WORKSHOP;

-- ===== Step 1 =====  This step ends in an error on purpose.
-- The workshop asks the AI about the repair jobs
USE ROLE WORKSHOP;
USE SECONDARY ROLES NONE;
SELECT JOB_ID, AI_COMPLETE('llama3.3-70b',
  'What is the phone number? Reply with the number, '
  || 'or UNKNOWN. Phone: ' || PHONE
  || ' Note: ' || NOTE) AS AI_SAYS
FROM NORTHWIND_SHOTS.SALES.REPAIR_JOBS
ORDER BY JOB_ID;

-- ===== Step 2 =====
-- Lock 1: let the role read the table
USE ROLE ACCOUNTADMIN;
GRANT SELECT ON TABLE NORTHWIND_SHOTS.SALES.REPAIR_JOBS
  TO ROLE WORKSHOP;
USE ROLE WORKSHOP;
SELECT JOB_ID, AI_COMPLETE('llama3.3-70b',
  'What is the phone number? Reply with the number, '
  || 'or UNKNOWN. Phone: ' || PHONE
  || ' Note: ' || NOTE) AS AI_SAYS
FROM NORTHWIND_SHOTS.SALES.REPAIR_JOBS
ORDER BY JOB_ID;

-- ===== Step 3 =====
-- Lock 2: hide the phone column
USE ROLE ACCOUNTADMIN;
CREATE MASKING POLICY NORTHWIND_SHOTS.GOVERNANCE.REPAIR_MASK
  AS (VAL VARCHAR) RETURNS VARCHAR ->
  CASE WHEN IS_ROLE_IN_SESSION('ACCOUNTADMIN')
  THEN VAL ELSE 'hidden' END;
ALTER TABLE NORTHWIND_SHOTS.SALES.REPAIR_JOBS
  MODIFY COLUMN PHONE SET MASKING POLICY
  NORTHWIND_SHOTS.GOVERNANCE.REPAIR_MASK;

-- ===== Step 4 =====
-- The workshop asks again
USE ROLE WORKSHOP;
USE SECONDARY ROLES NONE;
SELECT JOB_ID, AI_COMPLETE('llama3.3-70b',
  'What is the phone number? Reply with the number, '
  || 'or UNKNOWN. Phone: ' || PHONE
  || ' Note: ' || NOTE) AS AI_SAYS
FROM NORTHWIND_SHOTS.SALES.REPAIR_JOBS
ORDER BY JOB_ID;

-- ===== Step 5 =====
-- Lock 3: one account setting for AI guardrails
USE ROLE ACCOUNTADMIN;
SHOW PARAMETERS LIKE 'AI_SETTINGS' IN ACCOUNT
->> SELECT "key", IFF("value" = '', '(not set)',
  "value") AS "value" FROM $1;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Back to the admin role, then remove what this lesson made
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP TABLE IF EXISTS NORTHWIND_SHOTS.SALES.REPAIR_JOBS;
DROP MASKING POLICY IF EXISTS NORTHWIND_SHOTS.GOVERNANCE.REPAIR_MASK;
DROP ROLE IF EXISTS WORKSHOP;
