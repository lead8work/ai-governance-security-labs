-- Lesson 5.2: Stop data being moved out
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- A small schema for this lesson, with 60 invented riders
CREATE SCHEMA NORTHWIND_SHOTS.MAILING;
CREATE TABLE NORTHWIND_SHOTS.MAILING.RIDER_LIST AS
SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS RIDER_ID,
  'rider' || RIDER_ID || '@example.com' AS EMAIL
FROM TABLE(GENERATOR(ROWCOUNT => 60));
-- A place for exported files, inside the account
CREATE STAGE NORTHWIND_SHOTS.MAILING.EXPORTS;
-- A tag that marks private data and follows it when it is copied
CREATE TAG NORTHWIND_SHOTS.MAILING.RIDER_PRIVATE
  PROPAGATE = ON_DEPENDENCY_AND_DATA_MOVEMENT;
ALTER TABLE NORTHWIND_SHOTS.MAILING.RIDER_LIST
  SET TAG NORTHWIND_SHOTS.MAILING.RIDER_PRIVATE = 'yes';

-- ===== Step 1 =====
-- A rule, a policy, and the tag they protect
USE SCHEMA NORTHWIND_SHOTS.MAILING;
CREATE DATA MOVEMENT RULE EXPORT_CAP
  TYPE = 'COPY_INTO_INTERNAL_STAGE'
  MAX_ROWS AS () RETURNS INTEGER -> (40);
CREATE DATA MOVEMENT POLICY RIDER_LIMIT
  ENFORCE_RULES = (EXPORT_CAP);
ALTER TAG RIDER_PRIVATE
  SET DATA MOVEMENT POLICY RIDER_LIMIT;

-- ===== Step 2 =====  This step ends in an error on purpose.
-- Export the whole list: 60 riders
COPY INTO @EXPORTS/everyone
FROM RIDER_LIST;

-- ===== Step 3 =====
-- The same list, in two halves
COPY INTO @EXPORTS/part_one FROM
  (SELECT * FROM RIDER_LIST WHERE RIDER_ID <= 30);
COPY INTO @EXPORTS/part_two FROM
  (SELECT * FROM RIDER_LIST WHERE RIDER_ID > 30);

-- ===== Step 4 =====  This step ends in an error on purpose.
-- No exports, except for one role
ALTER DATA MOVEMENT RULE EXPORT_CAP
  SET MAX_ROWS AS () RETURNS INTEGER -> (
    CASE WHEN SYS_CONTEXT(
      'SNOWFLAKE$SESSION', 'ROLE') = 'EXPORT_TEAM'
    THEN NULL ELSE 0 END);
COPY INTO @EXPORTS/try_again FROM
  (SELECT * FROM RIDER_LIST WHERE RIDER_ID <= 30);

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Take the policy off the tag, then remove everything this lesson made
USE SCHEMA NORTHWIND_SHOTS.AGENTS;
ALTER TAG NORTHWIND_SHOTS.MAILING.RIDER_PRIVATE
  UNSET DATA MOVEMENT POLICY NORTHWIND_SHOTS.MAILING.RIDER_LIMIT;
DROP SCHEMA NORTHWIND_SHOTS.MAILING;

-- ===== From the slide: And for AI agents? =====
-- To read, not to run as it stands.
-- -- A rule for agents
-- CREATE DATA MOVEMENT RULE AGENT_CAP
--   TYPE = 'AGENT_ACCESS'
--   MAX_ROWS AS () RETURNS INTEGER -> (40);
