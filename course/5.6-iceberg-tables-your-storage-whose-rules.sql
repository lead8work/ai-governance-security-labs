-- Lesson 5.6: Iceberg tables: your storage, whose rules?
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- A small schema for this lesson
CREATE SCHEMA NORTHWIND_SHOTS.OPEN_FILES;

-- ===== Step 1 =====
-- An Iceberg table in Snowflake's own storage
USE SCHEMA NORTHWIND_SHOTS.OPEN_FILES;
CREATE ICEBERG TABLE TEST_RIDES
  (RIDER STRING, BIKE STRING, CITY STRING)
  CATALOG = 'SNOWFLAKE'
  EXTERNAL_VOLUME = 'SNOWFLAKE_MANAGED';
INSERT INTO TEST_RIDES VALUES
  ('Mia Sample', 'City bike', 'Madrid'),
  ('Leo Sample', 'Trail bike', 'Bilbao');

-- ===== Step 2 =====
-- Hide the riders' names, then look
CREATE MASKING POLICY HIDE_RIDER
  AS (V STRING) RETURNS STRING ->
  CASE WHEN CURRENT_ROLE() = 'RIDE_LEADER'
    THEN V ELSE '***' END;
ALTER ICEBERG TABLE TEST_RIDES MODIFY COLUMN
  RIDER SET MASKING POLICY HIDE_RIDER;
SELECT * FROM TEST_RIDES;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Take the policy off the column, then remove everything this lesson made
USE SCHEMA NORTHWIND_SHOTS.AGENTS;
ALTER ICEBERG TABLE NORTHWIND_SHOTS.OPEN_FILES.TEST_RIDES
  MODIFY COLUMN RIDER UNSET MASKING POLICY;
DROP SCHEMA NORTHWIND_SHOTS.OPEN_FILES;

-- ===== From the slide: The same table, in our bucket =====
-- To read, not to run as it stands.
-- -- Read this one, don't run it
-- CREATE ICEBERG TABLE TEST_RIDES_SWEDEN
--   (RIDER STRING, BIKE STRING, CITY STRING)
--   CATALOG = 'SNOWFLAKE'
--   EXTERNAL_VOLUME = 'NORTHWIND_SWEDEN'
--   BASE_LOCATION = 'test_rides';
