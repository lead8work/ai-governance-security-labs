-- Lesson 5.5: The EU AI Act and DORA in Snowflake terms
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Four log rows, by age. What would our job do?
SELECT $1 AS AGE_IN_DAYS,
  IFF($1 > 30, 'DELETED', 'kept') AS OUR_JOB,
  IFF(CURRENT_DATE - $1
      > DATEADD(MONTH, -6, CURRENT_DATE),
    'must stay', 'may go') AS SIX_MONTHS
FROM VALUES (10), (60), (170), (250);

-- ===== Step 2 =====
-- The same job, with the longer limit
SELECT $1 AS AGE_IN_DAYS,
  IFF(CURRENT_DATE - $1
      < DATEADD(MONTH, -6, CURRENT_DATE),
    'DELETED', 'kept') AS NEW_JOB,
  IFF(CURRENT_DATE - $1
      > DATEADD(MONTH, -6, CURRENT_DATE),
    'must stay', 'may go') AS SIX_MONTHS
FROM VALUES (10), (60), (170), (250);
