-- Lesson 2.8: Outside calls and secrets
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Step 1 =====
-- The quick version: where may our code go?
CREATE NETWORK RULE NORTHWIND_SHOTS.GOVERNANCE.TIRES_OUT
  MODE = EGRESS
  TYPE = HOST_PORT
  VALUE_LIST = ('0.0.0.0:443');

-- ===== Step 2 =====  This step ends in an error on purpose.
-- One supplier, but this address is made up
ALTER NETWORK RULE NORTHWIND_SHOTS.GOVERNANCE.TIRES_OUT
  SET VALUE_LIST = ('api.tires.example:443');

-- ===== Step 3 =====
-- One address that exists
ALTER NETWORK RULE NORTHWIND_SHOTS.GOVERNANCE.TIRES_OUT
  SET VALUE_LIST = ('example.com:443');
DESCRIBE NETWORK RULE NORTHWIND_SHOTS.GOVERNANCE.TIRES_OUT
->> SELECT "mode", "value_list" FROM $1;

-- ===== Step 4 =====
-- The supplier's key goes into a secret
CREATE SECRET NORTHWIND_SHOTS.GOVERNANCE.TIRE_KEY
  TYPE = GENERIC_STRING
  SECRET_STRING = 'invented-key-1';
DESCRIBE SECRET NORTHWIND_SHOTS.GOVERNANCE.TIRE_KEY
->> SELECT "name", "secret_type", "owner" FROM $1;

-- ===== Step 5 =====
-- The old key was seen. Put the new one in
ALTER SECRET NORTHWIND_SHOTS.GOVERNANCE.TIRE_KEY
  SET SECRET_STRING = 'invented-key-2';

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Clean up: nothing here was ever connected to the outside
DROP SECRET IF EXISTS NORTHWIND_SHOTS.GOVERNANCE.TIRE_KEY;
DROP NETWORK RULE IF EXISTS NORTHWIND_SHOTS.GOVERNANCE.TIRES_OUT;

-- ===== From the slide: The integration: address plus key =====
-- To read, not to run as it stands.
-- -- Tie the address and the key together
-- CREATE EXTERNAL ACCESS INTEGRATION TIRE_ACCESS
--   ALLOWED_NETWORK_RULES = (TIRES_OUT)
--   ALLOWED_AUTHENTICATION_SECRETS = (TIRE_KEY)
--   ENABLED = TRUE;

-- ===== From the slide: Return only what is needed =====
-- To read, not to run as it stands.
-- # Before: the error text can hold the key
-- return "Call failed: " + str(error)
-- 
-- # After: only what the reader needs
-- return "Stock is not available right now."
