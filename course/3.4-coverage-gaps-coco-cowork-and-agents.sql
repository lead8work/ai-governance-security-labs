-- Lesson 3.4: Coverage gaps: CoCo, CoWork and Agents
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Step 1 counts your own use from logs that are a few hours behind, so your numbers will differ.
-- Start here
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Which AI routes were used, and which can be scanned?
USE SCHEMA SNOWFLAKE.ACCOUNT_USAGE;
SELECT 'AI functions in SQL' AS ROUTE, 'no' AS CAN_SCAN,
  COUNT(*) AS USED FROM CORTEX_AI_FUNCTIONS_USAGE_HISTORY
UNION ALL SELECT 'Cortex REST API', 'no',
  COUNT(*) FROM CORTEX_REST_API_USAGE_HISTORY
UNION ALL SELECT 'Cortex Agents', 'yes',
  COUNT(*) FROM CORTEX_AGENT_USAGE_HISTORY
UNION ALL SELECT 'CoWork', 'yes',
  COUNT(*) FROM SNOWFLAKE_COWORK_USAGE_HISTORY
UNION ALL SELECT 'CoCo', 'yes',
  COUNT(*) FROM SNOWFLAKE_COCO_USAGE_HISTORY;

-- ===== Step 2 =====
-- Northwind's list: job, product, guardrails set there?
SELECT $1 AS JOB, $2 AS PRODUCT, $3 AS SET_THERE,
  IFF($2 IN ('Cortex Agent', 'CoWork', 'CoCo')
    AND $3 = 'yes', 'scanned', 'NOT SCANNED') AS RESULT
FROM VALUES
  ('Parts helper',  'Cortex Agent', 'yes'),
  ('Staff chat',    'CoWork',       'yes'),
  ('Review agent',  'AI_COMPLETE',  'yes'),
  ('Website texts', 'REST API',     'yes'),
  ('Code helper',   'CoCo',         'no');

-- ===== From the slide: Surprise one: the name =====
-- To read, not to run as it stands.
-- -- The job everybody calls "the review agent"
-- CREATE TASK READ_REVIEWS
--   SCHEDULE = '1 DAY'
-- AS
--   INSERT INTO REVIEW_ANSWERS
--   SELECT REVIEW_ID, AI_COMPLETE('llama3.3-70b',
--     'Is this a complaint? ' || REVIEW)
--   FROM NORTHWIND_SHOTS.SALES.REVIEWS;
