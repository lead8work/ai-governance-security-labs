-- Lesson 5.3: EU residency, read carefully
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- The AWS regions whose ID starts with eu
SHOW REGIONS
->> SELECT "region" AS REGION,
      "display_name" AS NAME
    FROM $1
    WHERE "cloud" = 'aws'
      AND "region" LIKE 'eu-%'
    ORDER BY REGION;

-- ===== From the slide: The value we would set =====
-- To read, not to run as it stands.
-- -- Read this one, don't run it
-- ALTER ACCOUNT
--   SET CORTEX_ENABLED_CROSS_REGION = 'AWS_EU';

-- ===== From the slide: The copy we make ourselves =====
-- To read, not to run as it stands.
-- -- Read this one, don't run it
-- CREATE REPLICATION GROUP RIDER_COPY
--   OBJECT_TYPES = DATABASES
--   ALLOWED_DATABASES = SALES
--   ALLOWED_ACCOUNTS = NORTHWIND.OHIO;
