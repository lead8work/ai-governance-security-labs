-- Lesson 5.4: Match the rule to the deployment
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Which AWS regions in the US can we choose here?
SHOW REGIONS
->> SELECT "region" AS REGION,
      "display_name" AS NAME
    FROM $1
    WHERE "cloud" = 'aws'
      AND "region" LIKE 'us-%'
    ORDER BY REGION;
