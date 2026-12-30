-- Lesson 2.6: Build an agent, then fence it in
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Wake the search service over the shop handbook
ALTER CORTEX SEARCH SERVICE NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH
  RESUME SERVING;

-- A role for the people at the shop counter, given to you for the test
CREATE ROLE IF NOT EXISTS COUNTER_STAFF;
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE COUNTER_STAFF TO USER IDENTIFIER($ME);
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE COUNTER_STAFF;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE COUNTER_STAFF;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.AGENTS TO ROLE COUNTER_STAFF;

-- ===== Step 1 =====
-- An agent with one tool: search the shop handbook
CREATE AGENT NORTHWIND_SHOTS.AGENTS.RULES_HELPER
FROM SPECIFICATION '
{"instructions": {"response": "Answer in ten words or less."},
 "tools": [{"tool_spec": {"type": "cortex_search",
   "name": "Handbook",
   "description": "Shop rules: returns, repairs, trade-in"}}],
 "tool_resources": {"Handbook": {"max_results": "2",
   "search_service": "NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH"}}}
';

-- ===== Step 2 =====
-- Ask it a question, as the admin
SET Q = '{"messages": [{"role": "user", "content": [{"type":
  "text", "text": "How long can I bring a bike back?"}]}]}';
SELECT FILTER(R:content::ARRAY, X -> X:type = 'text')
  [0]:text::STRING AS AGENT_ANSWER
FROM (SELECT PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'NORTHWIND_SHOTS.AGENTS.RULES_HELPER', $Q)) AS R);

-- ===== Step 3 =====
-- Give staff the agent, then ask as staff
GRANT USAGE ON AGENT NORTHWIND_SHOTS.AGENTS.RULES_HELPER
  TO ROLE COUNTER_STAFF;
USE ROLE COUNTER_STAFF;
USE SECONDARY ROLES NONE;
SELECT FILTER(R:content::ARRAY, X -> X:type = 'text')
  [0]:text::STRING AS AGENT_ANSWER
FROM (SELECT PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'NORTHWIND_SHOTS.AGENTS.RULES_HELPER', $Q)) AS R);

-- ===== Step 4 =====
-- Same question. This time, read the warning
SELECT SPLIT_PART(R:warnings[0]:message::STRING, ' - ', 1)
  AS WARNING
FROM (SELECT PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'NORTHWIND_SHOTS.AGENTS.RULES_HELPER', $Q)) AS R);

-- ===== Step 5 =====
-- The second door: the search service behind the tool
USE ROLE ACCOUNTADMIN;
GRANT USAGE ON CORTEX SEARCH SERVICE
  NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH
  TO ROLE COUNTER_STAFF;
USE ROLE COUNTER_STAFF;
SELECT FILTER(R:content::ARRAY, X -> X:type = 'text')
  [0]:text::STRING AS AGENT_ANSWER
FROM (SELECT PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'NORTHWIND_SHOTS.AGENTS.RULES_HELPER', $Q)) AS R);

-- ===== Step 6 =====  This step ends in an error on purpose.
-- Can staff change the agent?
ALTER AGENT NORTHWIND_SHOTS.AGENTS.RULES_HELPER
  SET COMMENT = 'Changed at the counter';

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Clean up: remove what this lesson made, and let the search sleep
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP AGENT IF EXISTS NORTHWIND_SHOTS.AGENTS.RULES_HELPER;
DROP ROLE IF EXISTS COUNTER_STAFF;
ALTER CORTEX SEARCH SERVICE NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH
  SUSPEND SERVING;

-- ===== From the slide: Stop when a tool is missing =====
-- To read, not to run as it stands.
-- {
--  "orchestration": {
--    "tool_not_accessible": "reject"
--  }
-- }
