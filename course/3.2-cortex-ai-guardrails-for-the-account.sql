-- Lesson 3.2: Cortex AI Guardrails for the account
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- 1. Which role are we using?
SELECT CURRENT_ROLE() AS MY_ROLE;

-- ===== Step 2 =====
-- 2. Where may AI requests run?
SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION'
  IN ACCOUNT
->> SELECT "key", "value" FROM $1;

-- ===== Step 3 =====
-- Three Northwind accounts against the list of six
SELECT $1 AS ACCOUNT, $2 AS SETTING,
  IFF($2 IN ('ANY_REGION', 'AWS_US', 'AWS_EU',
             'AWS_JP', 'AWS_APJ', 'AWS_GLOBAL'),
      'on the list', 'NOT ON THE LIST') AS GUARDRAILS
FROM VALUES
  ('Boston', 'AWS_US'),
  ('Dublin', 'AWS_EU'),
  ('London', 'AWS_UK');

-- ===== Step 4 =====
-- 3. Is this a government region?
SELECT IFF(CURRENT_REGION() ILIKE '%GOV%',
  'government', 'not government') AS REGION_KIND;

-- ===== Step 5 =====
-- 4. Is something set already?
SHOW PARAMETERS LIKE 'AI_SETTINGS' IN ACCOUNT
->> SELECT "key",
  IFF("value" = '', '(not set)', "value") AS "value"
FROM $1;

-- ===== From the slide: Turning them on, and off =====
-- To read, not to run as it stands.
-- -- Read only: how the setting would be written
-- ALTER ACCOUNT SET AI_SETTINGS = $$
--   guardrails:
--     advanced_prompt_injection:
--       - enabled: true
--         mode: LOG
-- $$;
-- 
-- -- And how it would be taken away again
-- ALTER ACCOUNT UNSET AI_SETTINGS;
