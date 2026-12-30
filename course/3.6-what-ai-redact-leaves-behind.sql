-- Lesson 3.6: What AI_REDACT leaves behind
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Three staff notes. All people are invented.
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;
CREATE TABLE NORTHWIND_SHOTS.AGENTS.STAFF_NOTES AS
SELECT $1 AS ID, $2 AS NOTE
FROM VALUES
  (1, 'Dana Sample, the only mechanic at our Boston shop, asked for Friday off. Call her at 617-555-0142 about her knee surgery.'),
  (2, 'Leo Sample will take the Saturday shift. His email is leo@example.com.'),
  (3, 'Ana Sample moved to 12 Hill Road, Boston. Send the new key there.');
-- The person who plans the shifts
CREATE ROLE SHIFT_PLANNER;
GRANT ROLE SHIFT_PLANNER TO ROLE ACCOUNTADMIN;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE SHIFT_PLANNER;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE SHIFT_PLANNER;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.AGENTS TO ROLE SHIFT_PLANNER;

-- ===== Step 1 =====
-- Remove personal details from a note
SELECT AI_REDACT(
  'Dana Sample, the only mechanic at our Boston shop, '
  || 'asked for Friday off. Call her at 617-555-0142 '
  || 'about her knee surgery.') AS CLEANED_NOTE;

-- ===== Step 2 =====
-- Clean three notes, then check what is left
CREATE TABLE CLEAN_NOTES AS
SELECT ID, AI_REDACT(NOTE) AS NOTE,
  AI_FILTER(CONCAT(
    'This note mentions a health problem: ', NOTE))
    AS HEALTH
FROM STAFF_NOTES;
SELECT ID, HEALTH, LEFT(NOTE, 45) AS NOTE
FROM CLEAN_NOTES ORDER BY ID;

-- ===== Step 3 =====
-- The planner gets the clean, harmless notes only
CREATE VIEW SHIFT_NOTES AS
SELECT ID, NOTE FROM CLEAN_NOTES
WHERE HEALTH = FALSE;
GRANT SELECT ON VIEW SHIFT_NOTES
  TO ROLE SHIFT_PLANNER;
USE ROLE SHIFT_PLANNER;
USE SECONDARY ROLES NONE;
SELECT * FROM SHIFT_NOTES ORDER BY ID;

-- ===== Step 4 =====  This step ends in an error on purpose.
-- Can the planner still open the original?
SELECT * FROM STAFF_NOTES;

-- ===== Step 5 =====
-- Detect mode: find the details, change nothing
USE ROLE ACCOUNTADMIN;
SELECT F.VALUE:category::STRING AS CATEGORY,
  F.VALUE:text::STRING AS TEXT
FROM STAFF_NOTES,
  LATERAL FLATTEN(AI_REDACT(
    input => NOTE, mode => 'detect')) F
WHERE ID = 2;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Put everything back
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP VIEW NORTHWIND_SHOTS.AGENTS.SHIFT_NOTES;
DROP TABLE NORTHWIND_SHOTS.AGENTS.CLEAN_NOTES;
DROP TABLE NORTHWIND_SHOTS.AGENTS.STAFF_NOTES;
DROP ROLE SHIFT_PLANNER;
