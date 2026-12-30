-- Lesson 4.10: Prompts are data too
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Steps 1 and 2 show what people asked the agent. The setup file asked it two questions.
-- A support role that may watch one agent
CREATE OR REPLACE ROLE PROMPT_SUPPORT;
GRANT ROLE PROMPT_SUPPORT TO ROLE ACCOUNTADMIN;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE PROMPT_SUPPORT;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE PROMPT_SUPPORT;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.AGENTS TO ROLE PROMPT_SUPPORT;
GRANT MONITOR ON AGENT NORTHWIND_SHOTS.AGENTS.SHOP_HELPER TO ROLE PROMPT_SUPPORT;
-- One private note about a rider (made up)
CREATE OR REPLACE TABLE NORTHWIND_SHOTS.AGENTS.RIDER_NOTES (NOTE VARCHAR);
INSERT INTO NORTHWIND_SHOTS.AGENTS.RIDER_NOTES
  VALUES ('Mia had knee surgery in May and needs a low saddle.');

-- ===== Step 1 =====
-- The support team asks: what did people type?
USE ROLE PROMPT_SUPPORT;
USE SECONDARY ROLES NONE;
SELECT TIMESTAMP::DATE AS ASKED_ON, COALESCE(RECORD_ATTRIBUTES
  :"ai.observability.record_root.input"::STRING, '(hidden)') AS QUESTION
FROM TABLE(SNOWFLAKE.LOCAL.GET_AI_OBSERVABILITY_EVENTS(
  'NORTHWIND_SHOTS', 'AGENTS', 'SHOP_HELPER', 'CORTEX AGENT'))
WHERE RECORD:name::STRING = 'AgentV2RequestResponseInfo' LIMIT 3;

-- ===== Step 2 =====
-- The same question, asked by the account admin
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
SELECT TIMESTAMP::DATE AS ASKED_ON, COALESCE(RECORD_ATTRIBUTES
  :"ai.observability.record_root.input"::STRING, '(hidden)') AS QUESTION
FROM TABLE(SNOWFLAKE.LOCAL.GET_AI_OBSERVABILITY_EVENTS(
  'NORTHWIND_SHOTS', 'AGENTS', 'SHOP_HELPER', 'CORTEX AGENT'))
WHERE RECORD:name::STRING = 'AgentV2RequestResponseInfo' LIMIT 3;

-- ===== Step 3 =====
-- A colleague types a private note into a prompt
SELECT AI_COMPLETE('llama3.3-70b',
  'Sum up this note in five words: '
  || 'Mia had knee surgery in May and needs a low saddle.'
) AS SUMMARY;

-- ===== Step 4 =====
-- What did the query log keep?
SELECT RIGHT(QUERY_TEXT, 105) AS LOGGED_TEXT
FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION())
WHERE QUERY_TEXT ILIKE '%AI_COMPLETE%'
  AND QUERY_TEXT NOT ILIKE '%QUERY_HISTORY%'
ORDER BY START_TIME DESC LIMIT 1;

-- ===== Step 5 =====
-- The same job, but the note stays in its table
SELECT AI_COMPLETE('llama3.3-70b',
  'Sum up this note in five words: ' || NOTE) AS SUMMARY
FROM NORTHWIND_SHOTS.AGENTS.RIDER_NOTES;

SELECT RIGHT(QUERY_TEXT, 105) AS LOGGED_TEXT
FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY_BY_SESSION())
WHERE QUERY_TEXT ILIKE '%AI_COMPLETE%'
  AND QUERY_TEXT NOT ILIKE '%QUERY_HISTORY%'
ORDER BY START_TIME DESC LIMIT 1;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Remove what this lesson made
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP TABLE IF EXISTS NORTHWIND_SHOTS.AGENTS.RIDER_NOTES;
DROP ROLE IF EXISTS PROMPT_SUPPORT;

-- ===== From the slide: The second lock =====
-- To read, not to run as it stands.
-- -- The second lock. We read this one and don't run it.
-- GRANT READ UNREDACTED
--   AI OBSERVABILITY EVENTS TABLE
--   ON ACCOUNT TO ROLE PROMPT_SUPPORT;
