-- Lesson 2.3: Allow one model, block the rest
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
-- Which models can the help desk use today?
USE ROLE HELP_DESK;
USE SECONDARY ROLES NONE;
SELECT AI_COMPLETE('mistral-large3',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 2 =====
-- First try: a normal revoke
USE ROLE ACCOUNTADMIN;
REVOKE APPLICATION ROLE
  SNOWFLAKE."CORTEX-MODEL-ROLE-ALL"
  FROM ROLE PUBLIC;
-- Is Mistral closed now?
USE ROLE HELP_DESK;
SELECT AI_COMPLETE('mistral-large3',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 3 =====
-- Look at Snowflake's own PUBLIC role
USE ROLE ACCOUNTADMIN;
SHOW GRANTS TO APPLICATION ROLE SNOWFLAKE.PUBLIC
->> SELECT "privilege", "name" FROM $1
WHERE "name" ILIKE '%MODEL-ROLE%';

-- ===== Step 4 =====
-- Close the default door, then open one model
CALL SNOWFLAKE.LOCAL.REVOKE_FROM_PUBLIC_APPLICATION_ROLE(
  'APP_ROLE', 'CORTEX-MODEL-ROLE-ALL');
GRANT APPLICATION ROLE
  SNOWFLAKE."CORTEX-MODEL-ROLE-LLAMA3.3-70B"
  TO ROLE HELP_DESK;
SHOW GRANTS TO ROLE HELP_DESK
->> SELECT "privilege", "name" FROM $1
WHERE "granted_on" = 'APPLICATION_ROLE';

-- ===== Step 5 =====
-- The model we allowed
USE ROLE HELP_DESK;
SELECT AI_COMPLETE('llama3.3-70b',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 6 =====  This step ends in an error on purpose.
-- Any other model
SELECT AI_COMPLETE('mistral-large3',
  'Say hello in one word.') AS ANSWER;

-- ===== Step 7 =====
-- The same question, with your other roles on
USE SECONDARY ROLES ALL;
SELECT AI_COMPLETE('mistral-large3',
  'Say hello in one word.') AS ANSWER;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Open the default door to all models again
USE ROLE ACCOUNTADMIN;
CALL SNOWFLAKE.LOCAL.GRANT_TO_PUBLIC_APPLICATION_ROLE(
  'APP_ROLE', 'CORTEX-MODEL-ROLE-ALL');
-- Remove the practice role
DROP ROLE IF EXISTS HELP_DESK;
