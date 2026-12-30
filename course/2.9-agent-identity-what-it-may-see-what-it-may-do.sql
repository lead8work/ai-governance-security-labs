-- Lesson 2.9: Agent identity: what it may see, what it may do
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Is an agent at work in this session?
SELECT CURRENT_ROLE() AS MY_ROLE,
  SYS_CONTEXT('SNOWFLAKE$CURRENT',
    'IS_AGENT_ACTIVATED') AS AGENT_AT_WORK;

-- ===== Step 2 =====
-- The rule: agents see stars, people see the number
SELECT CASE
  WHEN SYS_CONTEXT('SNOWFLAKE$CURRENT',
    'IS_AGENT_ACTIVATED')::BOOLEAN = TRUE
  THEN '********'
  ELSE '555-0101'
END AS PHONE_SHOWN;

-- ===== From the slide: One setting wakes the rule =====
-- To read, not to run as it stands.
-- -- Every session of this app now counts as an agent's
-- ALTER SECURITY INTEGRATION ASSISTANT_APP
--   SET IS_AGENTIC = TRUE;
