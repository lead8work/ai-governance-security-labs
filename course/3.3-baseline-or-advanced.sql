-- Lesson 3.3: Baseline or advanced?
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- A small invented copy of the guardrail record, so we can practice counting
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;
CREATE TABLE NORTHWIND_SHOTS.AGENTS.PRACTICE_SCANS AS
SELECT $1 AS REQUEST_ID, $2 AS TOOL, $3 AS GUARDRAILS_SIGNAL
FROM VALUES
  ('R-1', 'web_search', TRUE),
  ('R-1', 'web_search', TRUE),
  ('R-1', 'sql_execute', TRUE),
  ('R-1', 'sql_execute', TRUE),
  ('R-2', 'sql_execute', FALSE),
  ('R-3', 'web_search', FALSE);

-- ===== Step 1 =====
-- Our practice copy: one row for each scan
SELECT REQUEST_ID, TOOL, GUARDRAILS_SIGNAL
FROM PRACTICE_SCANS
ORDER BY REQUEST_ID, TOOL DESC;

-- ===== Step 2 =====
-- The same flagged rows, counted two ways
SELECT COUNT(*) AS FLAGGED_ROWS,
  COUNT(DISTINCT REQUEST_ID) AS FLAGGED_REQUESTS
FROM PRACTICE_SCANS
WHERE GUARDRAILS_SIGNAL = TRUE;

-- ===== Step 3 =====
-- The real record of this account
SELECT COUNT(*) AS SCANS
FROM SNOWFLAKE.ACCOUNT_USAGE
  .CORTEX_AI_GUARDRAILS_USAGE_HISTORY;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Put everything back
USE ROLE ACCOUNTADMIN;
DROP TABLE NORTHWIND_SHOTS.AGENTS.PRACTICE_SCANS;
