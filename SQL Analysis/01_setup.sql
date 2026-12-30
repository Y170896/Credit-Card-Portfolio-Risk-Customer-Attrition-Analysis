-- =====================================================================
-- Credit Card Portfolio Risk & Customer Attrition Analysis
-- 01_setup.sql : create the database and the customers table
-- Run once, then import data/BankChurners_clean.csv into `customers`
-- (MySQL Workbench > right-click table > Table Data Import Wizard)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS credit_card_risk;
USE credit_card_risk;

-- Uncomment only for a fresh start: this deletes the table and its data
-- DROP TABLE IF EXISTS customers;

CREATE TABLE IF NOT EXISTS customers (
  CLIENTNUM                VARCHAR(15) PRIMARY KEY,
  Attrition_Flag           VARCHAR(20),
  Customer_Age             INT,
  Gender                   CHAR(1),
  Dependent_count          INT,
  Education_Level          VARCHAR(20),
  Marital_Status           VARCHAR(20),
  Income_Category          VARCHAR(20),
  Card_Category            VARCHAR(10),
  Months_on_book           INT,
  Total_Relationship_Count INT,
  Months_Inactive_12_mon   INT,
  Contacts_Count_12_mon    INT,
  Credit_Limit             DECIMAL(12,2),
  Total_Revolving_Bal      INT,
  Avg_Open_To_Buy          DECIMAL(12,2),
  Total_Amt_Chng_Q4_Q1     DECIMAL(8,3),
  Total_Trans_Amt          INT,
  Total_Trans_Ct           INT,
  Total_Ct_Chng_Q4_Q1      DECIMAL(8,3),
  Avg_Utilization_Ratio    DECIMAL(6,3),
  -- Columns derived in Excel (Power Query + formulas)
  Churn_Flag               INT,           -- 1 = attrited, 0 = existing
  Age_Band                 VARCHAR(10),
  Tenure_Band              VARCHAR(10),
  Utilization_Band         VARCHAR(25),
  High_Value_Flag          INT,           -- top 25% by Total_Trans_Amt
  Inactivity_Flag          INT,           -- 3+ inactive months
  Spend_Drop_Flag          INT,           -- Total_Ct_Chng_Q4_Q1 < 0.5
  Est_Annual_Revenue       DECIMAL(12,4)  -- estimated, see Excel Assumptions sheet
);

-- Reconciliation check after import (expected: 10127 | 1627 | 16.07)
SELECT COUNT(*)                     AS total_customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,2) AS attrition_pct
FROM customers;
