-- Lesson 2.2: Pick the right Cortex role
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- The help desk role, given to you so you can test as it
USE ROLE ACCOUNTADMIN;
CREATE ROLE IF NOT EXISTS HELP_DESK;
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE HELP_DESK TO USER IDENTIFIER($ME);
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE HELP_DESK;

-- ===== Step 1 =====
-- The ready-made AI roles
SHOW DATABASE ROLES IN DATABASE SNOWFLAKE
->> SELECT "name" FROM $1
WHERE "name" ILIKE 'CORTEX%USER'
  OR "name" = 'AI_FUNCTIONS_USER'
ORDER BY 1;

-- ===== Step 2 =====
-- The help desk gets one small key
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER
  TO ROLE HELP_DESK;
-- What AI does the help desk have now?
SHOW GRANTS TO ROLE HELP_DESK
->> SELECT "privilege", "name" FROM $1
WHERE "granted_on" = 'DATABASE_ROLE';

-- ===== Step 3 =====
-- Agents only? Let's try something else
USE ROLE HELP_DESK;
USE SECONDARY ROLES NONE;
SELECT AI_COMPLETE('llama3.3-70b',
  'Say hello in one word.') AS ANSWER;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Remove the practice role
USE ROLE ACCOUNTADMIN;
DROP ROLE IF EXISTS HELP_DESK;

-- ===== From the slide: The big key goes first =====
-- To read, not to run as it stands.
-- -- 1. Take the big key and the SQL privilege from PUBLIC
-- REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER
--   FROM ROLE PUBLIC;
-- REVOKE USE AI FUNCTIONS ON ACCOUNT
--   FROM ROLE PUBLIC;
-- 
-- -- 2. Now the small key is the only one
-- GRANT DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER
--   TO ROLE HELP_DESK;

-- ===== From the slide: Two grants for AI in SQL =====
-- To read, not to run as it stands.
-- -- The returns desk runs one AI function, no others
-- GRANT DATABASE ROLE SNOWFLAKE.AI_FUNCTIONS_USER
--   TO ROLE RETURNS_DESK;
-- GRANT USE AI FUNCTION AI_EXTRACT ON ACCOUNT
--   TO ROLE RETURNS_DESK;
