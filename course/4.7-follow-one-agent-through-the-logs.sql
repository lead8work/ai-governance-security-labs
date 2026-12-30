-- Lesson 4.7: Follow one agent through the logs
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- This lesson reads what the agent SHOP_HELPER has already done.
-- The setup file asked it two questions. If you ran that file less than three hours
-- ago, come back later: ACCESS_HISTORY can be up to three hours behind.
USE WAREHOUSE AI_WH;

-- ===== Step 1 =====
-- Step 1: the SQL that an agent wrote
SELECT AGENT_TYPE,
  LEFT(REGEXP_REPLACE(QUERY_TEXT, '[ \n]+', ' '), 75) AS SQL_TEXT
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE AGENT_TYPE = 'CORTEX_AGENT'
  AND QUERY_TEXT ILIKE '%phone% NORTHWIND_SHOTS.AGENTS.RIDERS%'
ORDER BY START_TIME DESC LIMIT 1;

-- ===== Step 2 =====
-- Step 2: which agent was it, and which table?
SELECT SPLIT_PART(A.AGENTS_INFO[0]:agentName, '.', 3) AS AGENT,
  O.VALUE:objectName::STRING AS TABLE_NAME,
  COUNT(*) AS QUERIES
FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY A,
  LATERAL FLATTEN(A.DIRECT_OBJECTS_ACCESSED) O
WHERE TABLE_NAME = 'NORTHWIND_SHOTS.AGENTS.RIDERS'
  AND AGENT IS NOT NULL
GROUP BY 1, 2;

-- ===== Step 3 =====
-- Step 3: did a policy apply?
SELECT
  COALESCE(SPLIT_PART(A.POLICIES_REFERENCED[0]:columns[0]
    :policies[0]:policyName, '.', 3), 'none') AS POLICY,
  COUNT(*) AS QUERIES
FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY A,
  LATERAL FLATTEN(A.DIRECT_OBJECTS_ACCESSED) O
WHERE O.VALUE:objectName = 'NORTHWIND_SHOTS.AGENTS.RIDERS'
  AND A.AGENTS_INFO[0]:agentName ILIKE '%.SHOP_HELPER'
GROUP BY 1 ORDER BY 2 DESC;

-- ===== Step 4 =====
-- Step 4: which columns did each query read?
SELECT ARRAY_TO_STRING(ARRAY_SORT(TRANSFORM(O.VALUE:columns::ARRAY,
    C -> C:columnName::STRING)), ', ') AS COLUMNS_READ,
  COALESCE(SPLIT_PART(A.POLICIES_REFERENCED[0]:columns[0]
    :policies[0]:policyName, '.', 3), 'none') AS POLICY,
  COUNT(*) AS QUERIES
FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY A,
  LATERAL FLATTEN(A.DIRECT_OBJECTS_ACCESSED) O
WHERE O.VALUE:objectName = 'NORTHWIND_SHOTS.AGENTS.RIDERS'
  AND A.AGENTS_INFO[0]:agentName ILIKE '%.SHOP_HELPER'
GROUP BY 1, 2 ORDER BY 3 DESC;

-- ===== From the slide: When one agent calls another =====
-- To read, not to run as it stands.
-- -- agents_info for one query (an example)
-- [
--   { "agentName": "STOCK_AGENT" },
--   { "agentName": "FRONT_DESK" }
-- ]
