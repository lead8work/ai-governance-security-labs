-- Lesson 5.1: Data stays here, processing may not
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Where is this account?
SELECT CURRENT_REGION() AS OUR_REGION;

-- ===== Step 2 =====
-- Where may its AI requests be processed?
SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION'
  IN ACCOUNT
->> SELECT "key", "value" FROM $1;

-- ===== Step 3 =====
-- One job card: the text we send to the AI
SELECT AI_COMPLETE('llama3.3-70b',
  'Is this repair about brakes or gears? '
  || 'Answer with one word. '
  || 'Note: Mia Sample, 555-0101. '
  || 'The brakes squeal when wet.') AS PART;

-- ===== Step 4 =====
-- The same setting, with two more columns
SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION'
  IN ACCOUNT
->> SELECT "default", "value", "level" FROM $1;

-- ===== From the slide: Changing the setting =====
-- To read, not to run as it stands.
-- -- Read this one, don't run it
-- ALTER ACCOUNT
--   SET CORTEX_ENABLED_CROSS_REGION = 'AWS_US';
