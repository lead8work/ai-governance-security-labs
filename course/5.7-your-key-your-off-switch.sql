-- Lesson 5.7: Your key, your off switch
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Does old data get a new key here?
SHOW PARAMETERS LIKE 'PERIODIC_DATA_REKEYING'
  IN ACCOUNT
->> SELECT "key", "value" FROM $1;

-- ===== Step 2 =====
-- Did we bring a key of our own?
SELECT SYSTEM$GET_CMK_INFO() AS OUR_OWN_KEY;

-- ===== From the slide: The first idea =====
-- To read, not to run as it stands.
-- -- Read this one, don't run it
-- ALTER ACCOUNT
--   SET PERIODIC_DATA_REKEYING = TRUE;
