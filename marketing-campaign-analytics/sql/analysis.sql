-- ============================================================
-- Marketing Campaign Analytics — analysis.sql
-- Dataset: Kaggle "Marketing Campaign" (iFood/CRM), ~2,240 customers
-- Table:   campaign  (one row = one customer)
-- Tool:    DB Browser for SQLite  →  Execute SQL tab
-- Run each block separately. Read the result before moving on.
-- ============================================================


-- ------------------------------------------------------------
-- SANITY CHECK (Phase 1) — prove the data loaded correctly
-- Expect ~2240. If you get 1, the CSV separator was wrong on
-- import: re-import with field separator = ;  (semicolon).
-- ------------------------------------------------------------
SELECT COUNT(*) FROM campaign;


-- ------------------------------------------------------------
-- Q1 — Who responds to the campaign?
-- Response is 0/1, so AVG(Response) = the proportion who responded.
-- GROUP BY runs that average separately inside each income band.
-- Read: which band has the highest response_rate_pct?  = targeting signal.
-- The WHERE drops the handful of blank Income rows (real data is messy).
-- ------------------------------------------------------------
SELECT
    CASE WHEN Income < 30000 THEN '1_Low'
         WHEN Income < 60000 THEN '2_Mid'
         WHEN Income < 90000 THEN '3_High'
         ELSE '4_Very High' END AS income_band,
    COUNT(*)                     AS customers,
    ROUND(AVG(Response) * 100, 1) AS response_rate_pct
FROM campaign
WHERE Income IS NOT NULL AND Income <> ''
GROUP BY income_band;


-- ------------------------------------------------------------
-- Q2 — How do responders differ from everyone else?  (CORE COMPARISON)
-- Two rows come back: Response = 0 (didn't respond), Response = 1 (did).
-- Compare avg_income and avg_total_spend across the two.
-- If responders earn and spend more → "the campaign reaches high-value customers."
-- This is the number that goes on the resume.
-- ------------------------------------------------------------
SELECT
    Response,
    COUNT(*)              AS customers,
    ROUND(AVG(Income), 0) AS avg_income,
    ROUND(AVG(MntWines + MntFruits + MntMeatProducts
            + MntFishProducts + MntSweetProducts + MntGoldProds), 0) AS avg_total_spend
FROM campaign
WHERE Income IS NOT NULL AND Income <> ''
GROUP BY Response;


-- ------------------------------------------------------------
-- Q3 — Which channel drives purchases?
-- The biggest number is where customers actually buy.
-- Your channel-spend recommendation follows directly from it.
-- ------------------------------------------------------------
SELECT
    SUM(NumWebPurchases)     AS web,
    SUM(NumCatalogPurchases) AS catalog,
    SUM(NumStorePurchases)   AS store
FROM campaign;


-- ============================================================
-- EXTRA COLOUR (optional) — run these if you want more to say.
-- Skip if you're short on time; the three questions above are enough.
-- ============================================================

-- Extra 1 — Response rate by education level
-- Same idea as Q1 but grouped by Education instead of income band.
SELECT
    Education,
    COUNT(*)                      AS customers,
    ROUND(AVG(Response) * 100, 1) AS response_rate_pct
FROM campaign
GROUP BY Education
ORDER BY response_rate_pct DESC;

-- Extra 2 — Category-level spend (where does the money go?)
-- Total spend per product category across all customers.
SELECT
    SUM(MntWines)        AS wines,
    SUM(MntFruits)       AS fruits,
    SUM(MntMeatProducts) AS meat,
    SUM(MntFishProducts) AS fish,
    SUM(MntSweetProducts) AS sweets,
    SUM(MntGoldProds)    AS gold
FROM campaign;
