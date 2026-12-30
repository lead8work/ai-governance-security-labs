-- Lesson 1.7: Who can use your fine-tuned model
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

-- ===== From the slide: 1. Make it =====
-- To read, not to run as it stands.
-- -- What the role DATA_TEAM needs to make a model
-- GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER
--   TO ROLE DATA_TEAM;
-- GRANT USAGE ON DATABASE SALES_DB
--   TO ROLE DATA_TEAM;
-- GRANT CREATE MODEL ON SCHEMA MODELS_DB.TUNED
--   TO ROLE DATA_TEAM;

-- ===== From the slide: 2. Use it =====
-- To read, not to run as it stands.
-- -- What the role SHOP_STAFF needs to use it
-- GRANT USAGE ON DATABASE MODELS_DB
--   TO ROLE SHOP_STAFF;
-- GRANT USAGE ON SCHEMA MODELS_DB.TUNED
--   TO ROLE SHOP_STAFF;
-- GRANT USAGE ON MODEL MODELS_DB.TUNED.REPLIES
--   TO ROLE SHOP_STAFF;

-- ===== From the slide: Calling your own model =====
-- To read, not to run as it stands.
-- -- Shop staff ask the tuned model
-- SELECT AI_COMPLETE(
--   'MODELS_DB.TUNED.REPLIES',
--   'Write a short reply: the bell fell off.'
-- );

-- ===== From the slide: 3. Read the results without opening the model =====
-- To read, not to run as it stands.
-- -- The owner copies the numbers into a table first
-- -- Then Nora's role gets the right to read it
-- GRANT SELECT ON TABLE MODELS_DB.TUNED.RESULTS
--   TO ROLE ANALYST;
