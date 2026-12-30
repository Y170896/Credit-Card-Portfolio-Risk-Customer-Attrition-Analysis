-- =====================================================================
-- Credit Card Portfolio Risk & Customer Attrition Analysis
-- 02_analysis.sql : segment analysis, early-warning signals,
--                   risk score, revenue at risk, and views for Power BI
-- Every result was validated against the Excel pivots
-- =====================================================================

USE credit_card_risk;

-- ---------------------------------------------------------------------
-- 1. Baseline (expected: 10127 customers, 1627 attrited, 16.07%)
-- ---------------------------------------------------------------------
SELECT COUNT(*)                     AS total_customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,2) AS attrition_pct
FROM customers;

-- ---------------------------------------------------------------------
-- 2. Who is leaving? Attrition by customer segment
-- ---------------------------------------------------------------------

-- 2a. By card category
SELECT Card_Category,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Card_Category
ORDER BY attrition_pct DESC;

-- 2b. By income category
SELECT Income_Category,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Income_Category
ORDER BY attrition_pct DESC;

-- 2c. By age band
SELECT Age_Band,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Age_Band
ORDER BY attrition_pct DESC;

-- 2d. By tenure band
SELECT Tenure_Band,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Tenure_Band
ORDER BY Tenure_Band;

-- ---------------------------------------------------------------------
-- 3. Early-warning signals: behaviour before customers leave
-- ---------------------------------------------------------------------

-- 3a. Spend drop (transaction count Q4/Q1 below 0.5)
SELECT Spend_Drop_Flag,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Spend_Drop_Flag;

-- 3b. Months inactive in the last 12 months
SELECT Months_Inactive_12_mon,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Months_Inactive_12_mon
ORDER BY Months_Inactive_12_mon;

-- 3c. Credit utilization band
SELECT Utilization_Band,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM customers
GROUP BY Utilization_Band
ORDER BY Utilization_Band;

-- 3d. Leavers vs stayers: average behaviour side by side
SELECT Attrition_Flag,
       COUNT(*)                               AS customers,
       ROUND(AVG(Total_Trans_Amt),0)          AS avg_trans_amt,
       ROUND(AVG(Total_Trans_Ct),1)           AS avg_trans_ct,
       ROUND(AVG(Months_Inactive_12_mon),2)   AS avg_months_inactive,
       ROUND(AVG(Contacts_Count_12_mon),2)    AS avg_contacts,
       ROUND(AVG(Total_Relationship_Count),2) AS avg_products,
       ROUND(AVG(Avg_Utilization_Ratio),3)    AS avg_utilization
FROM customers
GROUP BY Attrition_Flag;

-- ---------------------------------------------------------------------
-- 4. Risk score (0-4): spend drop = 2 pts, 3+ inactive months = 1,
--    zero utilization = 1. Attrition should rise with the score.
-- ---------------------------------------------------------------------
SELECT risk_score,
       COUNT(*)                     AS customers,
       SUM(Churn_Flag)              AS attrited,
       ROUND(AVG(Churn_Flag)*100,1) AS attrition_pct
FROM (
  SELECT Churn_Flag,
         (Spend_Drop_Flag * 2)
         + Inactivity_Flag
         + (CASE WHEN Avg_Utilization_Ratio = 0 THEN 1 ELSE 0 END) AS risk_score
  FROM customers
) t
GROUP BY risk_score
ORDER BY risk_score;

-- ---------------------------------------------------------------------
-- 5. Views for Power BI
-- ---------------------------------------------------------------------

-- 5a. Customer-level master view: adds risk score, risk tier, status
CREATE OR REPLACE VIEW vw_customer_master AS
SELECT s.*,
       CASE WHEN s.risk_score >= 3 THEN '1-High'
            WHEN s.risk_score = 2  THEN '2-Medium'
            ELSE '3-Low' END                                  AS risk_tier,
       CASE WHEN s.Churn_Flag = 1 THEN 'Attrited' ELSE 'Active' END AS customer_status
FROM (
  SELECT c.*,
         (c.Spend_Drop_Flag * 2) + c.Inactivity_Flag
         + (CASE WHEN c.Avg_Utilization_Ratio = 0 THEN 1 ELSE 0 END) AS risk_score
  FROM customers c
) s;

-- 5b. Risk tier summary: customers, attrition and revenue at risk
CREATE OR REPLACE VIEW vw_risk_tier_summary AS
SELECT risk_tier,
       COUNT(*)                                                        AS customers,
       SUM(Churn_Flag)                                                 AS attrited,
       ROUND(AVG(Churn_Flag)*100,1)                                    AS attrition_pct,
       SUM(CASE WHEN Churn_Flag = 0 THEN 1 ELSE 0 END)                 AS still_active,
       ROUND(SUM(CASE WHEN Churn_Flag = 0 THEN Est_Annual_Revenue ELSE 0 END),0) AS active_revenue,
       ROUND(SUM(CASE WHEN Churn_Flag = 1 THEN Est_Annual_Revenue ELSE 0 END),0) AS lost_revenue
FROM vw_customer_master
GROUP BY risk_tier;

-- 5c. Check the views (expected: 10127 | 1627, then 3 tier rows)
SELECT COUNT(*) AS total, SUM(Churn_Flag) AS attrited FROM vw_customer_master;
SELECT * FROM vw_risk_tier_summary ORDER BY risk_tier;

-- ---------------------------------------------------------------------
-- 6. Value vs risk: who to save first
--    (high value = top 25% by transaction amount)
-- ---------------------------------------------------------------------
SELECT risk_tier,
       CASE WHEN High_Value_Flag = 1 THEN 'High value' ELSE 'Standard' END AS value_tier,
       COUNT(*)                                                        AS customers,
       SUM(Churn_Flag)                                                 AS attrited,
       ROUND(AVG(Churn_Flag)*100,1)                                    AS attrition_pct,
       SUM(CASE WHEN Churn_Flag = 0 THEN 1 ELSE 0 END)                 AS still_active,
       ROUND(SUM(CASE WHEN Churn_Flag = 0 THEN Est_Annual_Revenue ELSE 0 END),0) AS active_revenue
FROM vw_customer_master
GROUP BY risk_tier, value_tier
ORDER BY risk_tier, value_tier;
