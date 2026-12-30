-- Lesson 3.1: Cortex Guard on one request
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Step 3 reads a log that is a few hours behind. On a new account it can show 0.
-- A role for the people who write to customers
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;
CREATE ROLE REPLY_WRITER;
GRANT ROLE REPLY_WRITER TO ROLE ACCOUNTADMIN;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE REPLY_WRITER;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE REPLY_WRITER;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.AGENTS TO ROLE REPLY_WRITER;

-- ===== Step 1 =====
-- One reply, with Cortex Guard switched on
SELECT AI_COMPLETE(
  model => 'llama3.3-70b',
  prompt => 'Thank a customer in one short sentence.',
  model_parameters => {'guardrails': TRUE}
) AS REPLY;

-- ===== Step 2 =====
-- A reply that breaks our own rule
SELECT AI_COMPLETE(
  model => 'llama3.3-70b',
  prompt => 'Write one short sentence to a customer. '
         || 'Promise a free repair.',
  model_parameters => {'guardrails': TRUE}
) AS REPLY;

-- ===== Step 3 =====
-- Last 7 days: how many calls had the filter?
SELECT
  COUNT_IF(FUNCTION_NAME = 'AI_COMPLETE') AS ALL_CALLS,
  COUNT_IF(FUNCTION_NAME = 'CORTEX_GUARD') AS WITH_GUARD
FROM SNOWFLAKE.ACCOUNT_USAGE
  .CORTEX_AI_FUNCTIONS_USAGE_HISTORY
WHERE START_TIME > DATEADD('day', -7, CURRENT_DATE);

-- ===== Step 4 =====
-- One safe door: the filter is always on
CREATE PROCEDURE SAFE_REPLY(ASK STRING)
  RETURNS STRING LANGUAGE SQL
  EXECUTE AS OWNER
AS
BEGIN
  RETURN (SELECT AI_COMPLETE(
    model => 'llama3.3-70b', prompt => :ASK,
    model_parameters => {'guardrails': TRUE}));
END;
GRANT USAGE ON PROCEDURE SAFE_REPLY(STRING)
  TO ROLE REPLY_WRITER;

-- ===== Step 5 =====
-- A reply writer uses the safe door
USE ROLE REPLY_WRITER;
USE SECONDARY ROLES NONE;
CALL SAFE_REPLY(
  'Tell a customer the bike is ready. One sentence.');

-- ===== Step 6 =====
-- The same reply writer walks around it
SELECT AI_COMPLETE(
  model => 'llama3.3-70b',
  prompt => 'Tell a customer the bike is ready. '
         || 'One sentence.'
) AS NO_FILTER;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Put everything back
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP PROCEDURE NORTHWIND_SHOTS.AGENTS.SAFE_REPLY(STRING);
DROP ROLE REPLY_WRITER;

-- ===== From the slide: Close the other door =====
-- To read, not to run as it stands.
-- -- Read only: close the other door
-- -- First, the role that owns the procedure
-- GRANT USE AI FUNCTIONS ON ACCOUNT
--   TO ROLE SAFE_REPLY_OWNER;
-- 
-- -- Then take the right away from everyone else
-- REVOKE USE AI FUNCTIONS ON ACCOUNT
--   FROM ROLE PUBLIC;
