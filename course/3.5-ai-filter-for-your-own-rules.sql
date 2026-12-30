-- Lesson 3.5: AI_FILTER for your own rules
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- Four replies an AI has drafted for customers. The last one has a huge chat log pasted in.
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;
CREATE TABLE NORTHWIND_SHOTS.AGENTS.DRAFT_REPLIES AS
SELECT 1 AS ID, 'Thank you for your order. It ships on Monday.' AS DRAFT
UNION ALL SELECT 2, 'Sorry about the wheel. We will repair it for free.'
UNION ALL SELECT 3, 'Bad brakes? Our repair will not cost you a cent.'
UNION ALL SELECT 4, 'Chat log: ' || REPEAT('We will call you about the wheel. ', 17000);

-- ===== Step 1 =====
-- Our own rule: does a review mention a safety problem?
SELECT REVIEW, AI_FILTER(CONCAT(
  'This review mentions a safety problem: ', REVIEW))
  AS SAFETY_PROBLEM
FROM NORTHWIND_SHOTS.SALES.REVIEWS;

-- ===== Step 2 =====
-- Does a drafted reply promise a free repair?
-- This can take about a minute
CREATE TABLE CHECKED_REPLIES AS
SELECT ID, DRAFT, AI_FILTER(CONCAT(
  'This reply promises a free repair: ', DRAFT))
  AS FREE_REPAIR
FROM DRAFT_REPLIES;
SELECT ID, LEFT(DRAFT, 50) AS DRAFT, FREE_REPAIR
FROM CHECKED_REPLIES ORDER BY ID;

-- ===== Step 3 =====
-- Two ways to write the same gate
SELECT ID, FREE_REPAIR,
  IFF(FREE_REPAIR = TRUE,  'HOLD', 'SEND') AS GATE_ONE,
  IFF(FREE_REPAIR = FALSE, 'SEND', 'HOLD') AS GATE_TWO
FROM CHECKED_REPLIES
ORDER BY ID;

-- ===== Step 4 =====
-- Why was there no answer?
-- This can take about a minute
SELECT ID, AI_FILTER(CONCAT(
  'This reply promises a free repair: ', DRAFT),
  return_error_details => TRUE):error::STRING AS WHY
FROM DRAFT_REPLIES
WHERE ID = 4;

-- ===== Step 5 =====
-- Check the short drafts on their own
WITH CHECKED AS (
  SELECT ID, AI_FILTER(CONCAT(
    'This reply promises a free repair: ', DRAFT))
    AS FREE_REPAIR
  FROM DRAFT_REPLIES
  WHERE LENGTH(DRAFT) < 5000)
SELECT ID, FREE_REPAIR,
  IFF(FREE_REPAIR = FALSE, 'SEND', 'HOLD') AS GATE_TWO
FROM CHECKED ORDER BY ID;

-- ===== Step 6 =====
-- More than two groups: AI_CLASSIFY
SELECT REVIEW,
  AI_CLASSIFY(REVIEW,
    ['praise', 'complaint', 'question']
  ):labels[0]::STRING AS ONE_LABEL,
  AI_CLASSIFY(REVIEW,
    ['praise', 'complaint', 'question'],
    {'output_mode': 'multi'}
  ):labels::STRING AS ALL_LABELS
FROM NORTHWIND_SHOTS.SALES.REVIEWS;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Put everything back
USE ROLE ACCOUNTADMIN;
DROP TABLE NORTHWIND_SHOTS.AGENTS.CHECKED_REPLIES;
DROP TABLE NORTHWIND_SHOTS.AGENTS.DRAFT_REPLIES;
