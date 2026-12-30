# Credit Card Portfolio Risk & Customer Attrition Analysis

An end-to-end analytics project that finds which credit card customers are likely to leave, what changes in their behaviour before they go, how much revenue is at risk, and where a retention team should act first.

**Tools:** Excel (Power Query) · MySQL · Power BI (DAX) · AI-assisted SQL

![Attrition Overview](Dashboard%20Images/Attrition%20Overview.png)
![Retention Priorities](Dashboard%20Images/Retention%20Priorities.jpg)

---

## The business problem

A bank's credit card portfolio is losing customers, and not every loss costs the same. The retention team cannot call 10,000+ cardholders, so it needs to know:

1. **Who** is leaving?
2. **What warning signs** show up before they leave?
3. **How much revenue** is at risk?
4. **Which customers to save first**, and with what action?

---

## Dataset

- **Source:** [Credit Card Customers (BankChurners), Kaggle](https://www.kaggle.com/datasets/sakshigoyal7/credit-card-customers)
- **Size:** 10,127 customers, 21 usable columns
- **Contents:** demographics, card type, credit limit, revolving balance, utilization, 12-month transaction amount and count, Q4/Q1 change, months inactive, bank contacts, and an attrition flag
- **Baseline:** 1,627 customers left, an attrition rate of **16.07%**

---

## Approach

### 1. Excel: cleaning and preparation
- Loaded the CSV through **Power Query**, removed two leftover model-output columns, and set data types (CLIENTNUM stored as text).
- Data-quality checks: 0 duplicates, 0 nulls. Found hidden missing values stored as the text "Unknown" (Education 1,519 · Marital status 749 · Income 1,112) and kept them as their own category instead of deleting 11–15% of customers.
- Created derived columns: `Churn_Flag`, `Age_Band`, `Tenure_Band`, `Utilization_Band`, `High_Value_Flag` (top 25% by spend), `Inactivity_Flag` (3+ inactive months) and `Spend_Drop_Flag`.
- Tested the spend-drop threshold: a cutoff of 0.5 (vs 0.7) separated leavers far better (50.9% vs 10.6% attrition).
- Built an **estimated annual revenue** column from stated assumptions (1.5% interchange, 18% APR on revolving balance, annual fee by card type), kept on an editable Assumptions sheet.
- Logged every decision in a **DQ_Log** sheet and built validation pivots as an answer key for SQL.

### 2. SQL (MySQL): analysis
- Reconciled row counts and attrition totals with Excel before any analysis.
- Attrition by segment (card, income, age, tenure) and by behaviour (spend drop, months inactive, utilization, leavers vs stayers).
- Built a **risk score (0–4)**: spend drop = 2 points, 3+ months inactive = 1, zero utilization = 1. Grouped into High / Medium / Low tiers.
- Calculated revenue at risk and a value × risk view, then created SQL **views** that feed Power BI.

### 3. Power BI: dashboard
Two pages with a shared dark theme, synced slicers, page navigation and a reset button.
- **Attrition Overview:** KPIs, early warning signals, attrition by months inactive, leavers by card usage, attrition by products held.
- **Retention Priorities:** high-risk KPIs, attrition by risk score, revenue at risk by segment, a **what-if slider** for retention uplift, and a retention action plan that updates with the filters.

### How I used AI
I used AI as a SQL and DAX assistant: I described the business question and table schema, reviewed the query it suggested, ran it, and **checked every result against my Excel pivots** before using it. Where the numbers didn't match, I debugged the logic myself.

---

## Key insights

- **Behaviour predicts attrition, demographics don't.** Attrition by income, age, tenure and card type stays within a narrow 13–17% range.
- **A sharp drop in spending is the strongest warning sign:** 50.9% attrition vs 10.6% for everyone else.
- **Customers who stop using their card are already leaving.** Zero-utilization customers are 24% of the base but 55% of all leavers.
- **Silence matters.** Attrition rises from 4.5% (1 inactive month) to 29.9% (4 inactive months).
- **Deeper relationships keep customers.** Customers with 1–2 products leave at about 26–28%, those with 3–6 products at 10–17%.
- **The risk score works:** attrition rises from 3.8% (score 0) to 81.4% (score 4).
- **341 high-risk customers are still active, carrying about $76K in estimated yearly revenue.** Most at-risk revenue sits with standard-value customers, so low-cost actions cover the biggest share.

## Recommendations

| Segment | Suggested action |
|---|---|
| High risk, high value | Personal call from a relationship manager |
| High risk, standard | Outbound call with a fee waiver offer |
| Medium risk, high value | Spend-based reward offer |
| Medium risk, standard | App or email nudge with a small cashback |
| Low risk | Loyalty upkeep and monthly monitoring |

Retaining 25% of the high-risk group would keep about 85 customers and protect roughly $19K a year.

---

## Limitations

- The data is a snapshot, so the findings show **association, not cause**. The next step would be to pilot these actions and measure the result.
- Revenue is **estimated** from stated assumptions, not real bank figures.
- Risk-score weights were set by judgment and tested on the same data.
- Small groups (e.g. Platinum, 20 customers) are too small to draw conclusions from.

---

## Repository structure

```
├── README.md
├── Data/               cleaned dataset (CSV)
├── Excel Analysis/     cleaning workbook with Assumptions, DQ_Log and validation pivots
├── SQL Analysis/       setup and analysis scripts
├── Power BI Analysis/  Power BI report (.pbix)
└── Dashboard Images/   dashboard screenshots
```

## How to explore

1. Download the `.pbix` from `Power BI Analysis/` and open it in Power BI Desktop (free).
2. Run `SQL Analysis/01_setup.sql`, import the CSV from `Data/` into MySQL, then run `SQL Analysis/02_analysis.sql`.
3. Open the Excel workbook to see every cleaning step and assumption.

---

**Yukti Dang** · [LinkedIn](https://www.linkedin.com/in/yuktidang/) · [Email](mailto:yuktidang1996@gmail.com)
