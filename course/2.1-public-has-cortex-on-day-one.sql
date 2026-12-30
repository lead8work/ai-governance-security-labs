-- Lesson 2.1: PUBLIC has Cortex on day one
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Two practice roles, both given to you so you can test as them
USE ROLE ACCOUNTADMIN;
CREATE ROLE IF NOT EXISTS SUMMER_TEMPS;
CREATE ROLE IF NOT EXISTS SHOP_STAFF;
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE SUMMER_TEMPS TO USER IDENTIFIER($ME);
GRANT ROLE SHOP_STAFF TO USER IDENTIFIER($ME);
-- Both may use the small warehouse, and nothing else
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE SUMMER_TEMPS;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE SHOP_STAFF;

-- ===== Step 1 =====
-- What did we give the summer temps?
SHOW GRANTS TO ROLE SUMMER_TEMPS
->> SELECT "privilege", "granted_on", "name" FROM $1;

-- ===== Step 2 =====
-- Can a temp use AI?
USE ROLE SUMMER_TEMPS;
USE SECONDARY ROLES NONE;
SELECT AI_COMPLETE('llama3.3-70b',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 3 =====
-- What does every user get by default?
USE ROLE ACCOUNTADMIN;
SHOW GRANTS TO ROLE PUBLIC
->> SELECT "privilege",
  IFF("granted_on" = 'ACCOUNT', '(this account)', "name") AS "name"
FROM $1
WHERE "name" ILIKE '%CORTEX_USER%'
  OR "privilege" ILIKE '%AI FUNCTIONS%';

-- ===== Step 4 =====  This step ends in an error on purpose.
-- Take both back from PUBLIC
REVOKE USE AI FUNCTIONS ON ACCOUNT
  FROM ROLE PUBLIC;
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER
  FROM ROLE PUBLIC;
-- Now ask as the shop staff, who should keep AI
USE ROLE SHOP_STAFF;
SELECT AI_COMPLETE('llama3.3-70b',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 5 =====
-- Give both to the role that should keep AI
USE ROLE ACCOUNTADMIN;
GRANT USE AI FUNCTIONS ON ACCOUNT
  TO ROLE SHOP_STAFF;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER
  TO ROLE SHOP_STAFF;
USE ROLE SHOP_STAFF;
SELECT AI_COMPLETE('llama3.3-70b',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 6 =====  This step ends in an error on purpose.
-- And the summer temps?
USE ROLE SUMMER_TEMPS;
SELECT AI_COMPLETE('llama3.3-70b',
  'Say hello in one word.') AS ANSWER;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Put the two default grants back on PUBLIC
USE ROLE ACCOUNTADMIN;
GRANT USE AI FUNCTIONS ON ACCOUNT TO ROLE PUBLIC;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE PUBLIC;
-- Remove the practice roles
DROP ROLE IF EXISTS SUMMER_TEMPS;
DROP ROLE IF EXISTS SHOP_STAFF;

-- ===== From the slide: Step 1: who uses AI today? =====
-- To read, not to run as it stands.
-- -- Who has called AI functions, and how often?
-- SELECT ROLE_NAMES[0]::STRING AS ROLE_NAME,
--   COUNT(*) AS CALLS
-- FROM SNOWFLAKE.ACCOUNT_USAGE
--   .CORTEX_AI_FUNCTIONS_USAGE_HISTORY
-- GROUP BY 1
-- ORDER BY 2 DESC;
