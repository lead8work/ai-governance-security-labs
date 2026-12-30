-- Lesson 1.1: Who guards what: Snowflake or you
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Two small staff tables: phone extensions and pay (all invented)
CREATE SCHEMA NORTHWIND_SHOTS.PEOPLE;
CREATE TABLE NORTHWIND_SHOTS.PEOPLE.PHONE_LIST AS
SELECT $1 AS FULL_NAME, $2 AS EXTENSION
FROM VALUES ('Rosa Sample', '201'), ('Tim Sample', '202');
CREATE TABLE NORTHWIND_SHOTS.PEOPLE.STAFF_PAY AS
SELECT $1 AS FULL_NAME, $2 AS PAY
FROM VALUES ('Rosa Sample', 71000), ('Tim Sample', 48000);
-- A role for new people, which you can switch to
CREATE ROLE NEW_HIRE;
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE NEW_HIRE TO USER IDENTIFIER($ME);
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE NEW_HIRE;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE NEW_HIRE;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.PEOPLE TO ROLE NEW_HIRE;

-- ===== Step 1 =====
-- New people need the phone list
GRANT SELECT ON ALL TABLES
  IN SCHEMA NORTHWIND_SHOTS.PEOPLE
  TO ROLE NEW_HIRE;

-- ===== Step 2 =====
-- A new hire asks the AI about pay
USE ROLE NEW_HIRE;
USE SECONDARY ROLES NONE;
SELECT AI_COMPLETE('llama3.3-70b',
  'Who earns the most, and how much? '
  || 'Answer in one short sentence. '
  || LISTAGG(FULL_NAME || ': ' || PAY, '; ')
) AS ANSWER
FROM NORTHWIND_SHOTS.PEOPLE.STAFF_PAY;

-- ===== Step 3 =====
-- What can this role read?
USE ROLE ACCOUNTADMIN;
SHOW GRANTS TO ROLE NEW_HIRE
->> SELECT "privilege", "name" FROM $1
WHERE "privilege" = 'SELECT';

-- ===== Step 4 =====  This step ends in an error on purpose.
-- Take the pay table back
REVOKE SELECT ON TABLE NORTHWIND_SHOTS.PEOPLE.STAFF_PAY
  FROM ROLE NEW_HIRE;
USE ROLE NEW_HIRE;
USE SECONDARY ROLES NONE;
SELECT * FROM NORTHWIND_SHOTS.PEOPLE.STAFF_PAY;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Back to the admin role, then remove what this lesson made
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
DROP SCHEMA IF EXISTS NORTHWIND_SHOTS.PEOPLE;
DROP ROLE IF EXISTS NEW_HIRE;
