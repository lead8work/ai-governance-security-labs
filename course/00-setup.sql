-- 00-setup: the shared practice objects. Run this file once, after the file for lesson 0.2.
-- Use your own practice account, never one from work. All names, numbers and notes are made up.
-- It takes about a minute. The lesson files that need something else make it themselves.
USE ROLE ACCOUNTADMIN;
USE SECONDARY ROLES ALL;
USE WAREHOUSE AI_WH;

-- ===== 1. The shop handbook, and a search over it (lessons 2.6 and 2.7) =====
CREATE OR REPLACE TABLE NORTHWIND_SHOTS.AGENTS.HANDBOOK
  (DOC_ID NUMBER, TITLE VARCHAR, BODY VARCHAR);
INSERT INTO NORTHWIND_SHOTS.AGENTS.HANDBOOK VALUES
  (1, 'Returns', 'Customers can return a bike within 30 days with the receipt.'),
  (2, 'Repairs', 'Brake repairs take two working days.'),
  (3, 'Trade-in', 'We take used bikes as part payment.');
CREATE OR REPLACE CORTEX SEARCH SERVICE NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH
  ON BODY
  ATTRIBUTES TITLE
  WAREHOUSE = AI_WH
  TARGET_LAG = '1 day'
  AS (SELECT DOC_ID, TITLE, BODY FROM NORTHWIND_SHOTS.AGENTS.HANDBOOK);

-- ===== 2. The shop's agent (lessons 4.6, 4.7 and 4.10) =====
CREATE OR REPLACE SEMANTIC VIEW NORTHWIND_SHOTS.AGENTS.RIDERS_SV
  TABLES (R AS NORTHWIND_SHOTS.AGENTS.RIDERS PRIMARY KEY (RIDER_ID))
  DIMENSIONS (R.FULL_NAME AS FULL_NAME, R.PHONE AS PHONE, R.CITY AS CITY)
  METRICS (R.TOTAL_BIKES AS SUM(BIKES));
CREATE OR REPLACE AGENT NORTHWIND_SHOTS.AGENTS.SHOP_HELPER FROM SPECIFICATION '
orchestration:
  budget:
    seconds: 40
    tokens: 16000
instructions:
  response: "Answer in one short sentence."
tools:
  - tool_spec:
      type: "cortex_search"
      name: "Handbook"
      description: "Shop rules: returns, repairs, trade-in"
  - tool_spec:
      type: "cortex_analyst_text_to_sql"
      name: "Riders"
      description: "Rider names, phones, cities and bikes"
tool_resources:
  Handbook:
    search_service: "NORTHWIND_SHOTS.AGENTS.HANDBOOK_SEARCH"
    max_results: "2"
  Riders:
    semantic_view: "NORTHWIND_SHOTS.AGENTS.RIDERS_SV"
    execution_environment:
      type: "warehouse"
      warehouse: "AI_WH"
';

-- ===== 3. Hide the riders' phone numbers from agents (lessons 4.4 and 4.7) =====
-- Lesson 4.4 reads a list that can be two hours behind, so run this file well before it.
CREATE OR REPLACE MASKING POLICY NORTHWIND_SHOTS.GOVERNANCE.PHONE_AGENT_MASK
  AS (VAL VARCHAR) RETURNS VARCHAR ->
  CASE WHEN SYS_CONTEXT('SNOWFLAKE$CURRENT', 'IS_AGENT_ACTIVATED')::BOOLEAN = TRUE
    THEN '***AGENT***' ELSE VAL END;
ALTER TABLE NORTHWIND_SHOTS.AGENTS.RIDERS
  MODIFY COLUMN PHONE SET MASKING POLICY NORTHWIND_SHOTS.GOVERNANCE.PHONE_AGENT_MASK FORCE;

-- ===== 4. Two finance roles (lesson 4.1) =====
CREATE ROLE IF NOT EXISTS FINANCE;
CREATE ROLE IF NOT EXISTS FINANCE_LEAD;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE FINANCE;
GRANT USAGE ON DATABASE NORTHWIND_SHOTS TO ROLE FINANCE;
GRANT USAGE ON SCHEMA NORTHWIND_SHOTS.SALES TO ROLE FINANCE;
GRANT ROLE FINANCE TO ROLE FINANCE_LEAD;
-- Give yourself the role, so you can test with it
SET ME = '"' || CURRENT_USER() || '"';
GRANT ROLE FINANCE_LEAD TO USER IDENTIFIER($ME);

-- ===== 5. The role that writes masking policies (lesson 4.5) =====
CREATE ROLE IF NOT EXISTS POLICY_ADMIN;
GRANT CREATE MASKING POLICY ON SCHEMA NORTHWIND_SHOTS.GOVERNANCE TO ROLE POLICY_ADMIN;
GRANT APPLY MASKING POLICY ON ACCOUNT TO ROLE POLICY_ADMIN;

-- ===== 6. Ask the agent two questions, so the log lessons have something to read =====
-- Lessons 4.6, 4.7 and 4.10 read what the agent has done. Some of Snowflake's logs
-- are up to three hours behind, so run this file at least three hours before 4.6 and 4.7.
SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN('NORTHWIND_SHOTS.AGENTS.SHOP_HELPER',
  '{"messages": [{"role": "user", "content": [{"type": "text",
    "text": "List the name and phone number of every rider."}]}]}') AS FIRST_ANSWER;
SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN('NORTHWIND_SHOTS.AGENTS.SHOP_HELPER',
  '{"messages": [{"role": "user", "content": [{"type": "text",
    "text": "How many riders are there?"}]}]}') AS SECOND_ANSWER;

SELECT 'Setup finished' AS STATUS;
