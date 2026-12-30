-- Lesson 0.3: Your first AI call in Snowflake
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- Three bike reviews, plain SQL
SELECT BIKE, REVIEW
FROM NORTHWIND_SHOTS.SALES.REVIEWS
ORDER BY REVIEW_ID;

-- ===== Step 2 =====
-- One question to an AI model
SELECT AI_COMPLETE(
  'llama3.3-70b',
  'Name one part of a bike. One word only.'
) AS ANSWER;

-- ===== Step 3 =====
-- The same function, once for each review
SELECT BIKE, AI_COMPLETE('llama3.3-70b',
  'In five words or fewer, what is '
  || 'the complaint? ' || REVIEW) AS COMPLAINT
FROM NORTHWIND_SHOTS.SALES.REVIEWS
ORDER BY REVIEW_ID;

-- ===== Step 4 =====
-- Now we also tell the model which bike it is
SELECT BIKE, AI_COMPLETE('llama3.3-70b',
  'In five words or fewer, what is '
  || 'the complaint about this ' || BIKE || '? '
  || REVIEW) AS COMPLAINT
FROM NORTHWIND_SHOTS.SALES.REVIEWS
ORDER BY REVIEW_ID;
