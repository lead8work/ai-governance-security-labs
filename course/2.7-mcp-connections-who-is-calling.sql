-- Lesson 2.7: MCP connections: who is calling?
-- First run the file for lesson 0.2, then 00-setup.sql, once. Use your own practice account, never one from work.

USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;
USE SCHEMA NORTHWIND_SHOTS.AGENTS;

-- ===== Setup (not shown in the video) =====
-- A role for the store managers who use the outside assistant
CREATE ROLE IF NOT EXISTS STORE_MANAGERS;

-- ===== Step 1 =====
-- A menu with one tool on it
CREATE MCP SERVER NORTHWIND_SHOTS.AGENTS.SHOP_MENU
FROM SPECIFICATION '
tools:
  - name: "handbook"
    title: "Shop handbook"
    description: "Shop rules: returns, repairs, trade-in"
    type: "CORTEX_SEARCH_SERVICE_QUERY"
    identifier: "NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH"
';

-- ===== Step 2 =====
-- Managers get the menu. What can they reach now?
GRANT USAGE ON MCP SERVER NORTHWIND_SHOTS.AGENTS.SHOP_MENU
  TO ROLE STORE_MANAGERS;
SHOW GRANTS TO ROLE STORE_MANAGERS
->> SELECT "privilege", "granted_on", "name" FROM $1;

-- ===== Clean up =====
USE ROLE ACCOUNTADMIN;
-- Clean up: remove what this lesson made
DROP MCP SERVER IF EXISTS NORTHWIND_SHOTS.AGENTS.SHOP_MENU;
DROP ROLE IF EXISTS STORE_MANAGERS;

-- ===== From the slide: Give the app a narrow role =====
-- To read, not to run as it stands.
-- -- Rosa starts with the narrow role
-- ALTER USER ROSA
--   SET DEFAULT_ROLE = 'STORE_READER';
-- 
-- -- The app may use that role and no other
-- ALTER SECURITY INTEGRATION ASSISTANT_APP
--   SET ALLOWED_ROLES_LIST = ('STORE_READER');

-- ===== From the slide: Read the trail =====
-- To read, not to run as it stands.
-- -- Who asked, with which role, through which agent?
-- SELECT START_TIME, USER_NAME, ROLE_NAME, AGENT_TYPE
-- FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
-- WHERE AGENT_TYPE IS NOT NULL
-- ORDER BY START_TIME DESC;
