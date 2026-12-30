-- Lesson 4.8: Read a Trust Center finding
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- This lesson only reads. It switches no scanner on and changes no setting.
-- Your account has its own findings, so your list can differ from the video.
-- On a new account it can be empty until Snowflake's first scan has run.
USE WAREHOUSE AI_WH;

-- ===== Step 1 =====
-- What did the Trust Center find?
SELECT SEVERITY,
  REGEXP_REPLACE(SCANNER_SHORT_DESCRIPTION,
    '^Ensure (that )?', '') AS SHOULD_BE_TRUE
FROM SNOWFLAKE.TRUST_CENTER.FINDINGS
WHERE TOTAL_AT_RISK_COUNT > 0
ORDER BY SEVERITY;

-- ===== Step 2 =====
-- Finding 1: is there a network policy on the account?
SHOW PARAMETERS LIKE 'NETWORK_POLICY' IN ACCOUNT
->> SELECT "key" AS SETTING,
      IFF("value" = '', '(empty)', 'set') AS ITS_VALUE
    FROM $1;

-- ===== Step 3 =====
-- Finding 2: read the reason, not only the title
SELECT SPLIT_PART(TRIM(RISK_DESCRIPTION, ' \n'), '.', 1)
  AS REASON
FROM SNOWFLAKE.TRUST_CENTER.FINDINGS
WHERE TOTAL_AT_RISK_COUNT > 0
  AND SCANNER_SHORT_DESCRIPTION ILIKE '%approved domains%';

-- ===== Step 4 =====
-- Any findings from the AI Security scanners?
SELECT COUNT(*) AS AI_FINDINGS
FROM SNOWFLAKE.TRUST_CENTER.FINDINGS
WHERE SCANNER_PACKAGE_ID = 'AI_SECURITY';

-- ===== Step 5 =====
-- Which scanner packages are switched on?
SELECT NAME, STATE AS SWITCHED_ON
FROM SNOWFLAKE.TRUST_CENTER.SCANNER_PACKAGES
ORDER BY NAME;
