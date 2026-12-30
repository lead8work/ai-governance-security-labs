-- Lesson 4.3: Let Snowflake find the sensitive columns
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- The customer list of the shop Northwind bought. All people are invented
CREATE OR REPLACE TABLE NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST AS
SELECT $1 AS C1, $2 AS C2, $3 AS C3, $4 AS C4, $5 AS C5
FROM VALUES
 ('Emma Berg', 'emma.berg@example.com', '212-555-0101', 'Oslo', 'New chain, paid cash.'),
 ('Noah Smith', 'noah.smith@example.com', '212-555-0102', 'Bergen', 'Call Emma Berg, 212-555-0101.'),
 ('Olivia Jones', 'olivia.jones@example.com', '212-555-0103', 'Oslo', 'Flat tire, front wheel.'),
 ('Liam Brown', 'liam.brown@example.com', '212-555-0104', 'Trondheim', 'Wants a bigger saddle.'),
 ('Sophia Miller', 'sophia.miller@example.com', '212-555-0105', 'Stavanger', 'Brakes checked in May.'),
 ('James Wilson', 'james.wilson@example.com', '212-555-0106', 'Oslo', 'Bell fell off, replaced.');

-- ===== Step 1 =====
-- The customer list from the shop we bought
SELECT * FROM NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST LIMIT 3;

-- ===== Step 2 =====
-- Ask Snowflake: what is in these columns?
CALL SYSTEM$CLASSIFY('NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST',
  {'auto_tag': false})
->> SELECT F.KEY AS COLUMN_NAME,
  F.VALUE:recommendation:semantic_category::STRING
    AS WHAT_IT_IS,
  F.VALUE:recommendation:privacy_category::STRING
    AS PRIVACY_TYPE
FROM $1 T,
  LATERAL FLATTEN(T.$1:classification_result) F;

-- ===== Step 3 =====
-- Give the columns honest names
ALTER TABLE NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST
  RENAME COLUMN C1 TO FULL_NAME;
ALTER TABLE NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST
  RENAME COLUMN C2 TO EMAIL;
ALTER TABLE NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST
  RENAME COLUMN C3 TO PHONE;
ALTER TABLE NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST
  RENAME COLUMN C4 TO CITY;
ALTER TABLE NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST
  RENAME COLUMN C5 TO NOTE;

-- ===== Step 4 =====
-- Ask again, and this time write the labels down
CALL SYSTEM$CLASSIFY('NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST',
  {'auto_tag': true})
->> SELECT F.KEY AS COLUMN_NAME,
  F.VALUE:recommendation:semantic_category::STRING
    AS WHAT_IT_IS,
  F.VALUE:recommendation:privacy_category::STRING
    AS PRIVACY_TYPE
FROM $1 T,
  LATERAL FLATTEN(T.$1:classification_result) F;

-- ===== Step 5 =====
-- Which columns say something about a person?
SELECT COLUMN_NAME, TAG_VALUE AS PRIVACY_TYPE
FROM TABLE(
  NORTHWIND_SHOTS.INFORMATION_SCHEMA.TAG_REFERENCES_ALL_COLUMNS(
    'NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST', 'table'))
WHERE TAG_NAME = 'PRIVACY_CATEGORY'
ORDER BY COLUMN_NAME;

-- ===== Step 6 =====
-- The table has labels now. What do people see?
SELECT FULL_NAME, PHONE, NOTE
FROM NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST LIMIT 3;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Remove the table. Its labels go with it
DROP TABLE IF EXISTS NORTHWIND_SHOTS.SALES.OLD_SHOP_LIST;
