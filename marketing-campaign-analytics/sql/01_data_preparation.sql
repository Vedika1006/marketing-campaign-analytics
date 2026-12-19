
PRAGMA table_info(campaign);
SELECT COUNT(*) FROM campaign;
SELECT
    COUNT(*) AS total_customers,
    COUNT(DISTINCT ID) AS unique_customers,
    COUNT(*) - COUNT(DISTINCT ID) AS duplicate_ids
FROM campaign;
SELECT
    COUNT(*) AS total_customers,
    SUM(
        CASE
            WHEN Income IS NULL
                 OR TRIM(Income) = ''
            THEN 1
            ELSE 0
        END
    ) AS missing_income
FROM campaign;
SELECT
    ID,
    Education,
    Marital_Status,
    Income,
    Response
FROM campaign
WHERE Income IS NULL
   OR TRIM(Income) = '';

   
SELECT
    MIN(Income) AS minimum_income,
    MAX(Income) AS maximum_income,
    ROUND(AVG(Income), 2) AS average_income
FROM campaign
WHERE Income IS NOT NULL;
SELECT
    ID,
    Income,
    Education,
    Response
FROM campaign
WHERE Income IS NOT NULL
ORDER BY Income DESC
LIMIT 10;
SELECT
    ID,
    Year_Birth,
    Education,
    Income
FROM campaign
ORDER BY Year_Birth ASC
LIMIT 10;

SELECT
    Education,
    COUNT(*) AS total_customers
FROM campaign
GROUP BY Education
ORDER BY total_customers DESC;

SELECT
    Response,
    COUNT(*) AS total_customers
FROM campaign
GROUP BY Response;

SELECT
    COUNT(DISTINCT Z_CostContact) AS unique_cost,
    COUNT(DISTINCT Z_Revenue) AS unique_revenue
FROM campaign;


CREATE VIEW campaign_cleaned AS
SELECT
    ID,
    Year_Birth,
    Education,
    Marital_Status,
    Income,
    Kidhome,
    Teenhome,
    Dt_Customer,
    Recency,

    MntWines,
    MntFruits,
    MntMeatProducts,
    MntFishProducts,
    MntSweetProducts,
    MntGoldProds,

    NumDealsPurchases,
    NumWebPurchases,
    NumCatalogPurchases,
    NumStorePurchases,
    NumWebVisitsMonth,

    AcceptedCmp1,
    AcceptedCmp2,
    AcceptedCmp3,
    AcceptedCmp4,
    AcceptedCmp5,
    Complain,
    Response,

    -- Total customer spending
    MntWines + MntFruits + MntMeatProducts
    + MntFishProducts + MntSweetProducts
    + MntGoldProds AS Total_Spend,

    -- Total children in household
    Kidhome + Teenhome AS Total_Children,

    -- Total purchases across channels
    NumWebPurchases + NumCatalogPurchases
    + NumStorePurchases AS Total_Purchases,

    -- Income segmentation
    CASE
        WHEN Income IS NULL
             OR TRIM(Income) = '' THEN 'Unknown'
        WHEN CAST(Income AS REAL) < 30000 THEN 'Low'
        WHEN CAST(Income AS REAL) < 60000 THEN 'Mid'
        WHEN CAST(Income AS REAL) < 90000 THEN 'High'
        ELSE 'Very High'
    END AS Income_Band,

    -- Campaign response labels
    CASE
        WHEN Response = 1 THEN 'Responded'
        WHEN Response = 0 THEN 'Not Responded'
        ELSE 'Unknown'
    END AS Response_Label,

    -- Standardise marital status
    CASE
        WHEN Marital_Status IN ('Absurd', 'YOLO', 'Alone')
        THEN 'Other'
        ELSE Marital_Status
    END AS Cleaned_Marital_Status,

    -- Income outlier flag
    CASE
        WHEN CAST(Income AS REAL) > 118350.5 THEN 1
        ELSE 0
    END AS Income_Outlier_Flag

FROM campaign;

SELECT *
FROM campaign_cleaned
LIMIT 5;

SELECT
    ID,
    Income,
    Income_Band,
    Total_Spend,
    Total_Children,
    Total_Purchases,
    Response_Label
FROM campaign_cleaned
LIMIT 5;

SELECT
    (SELECT COUNT(*) FROM campaign)
        AS original_records,

    (SELECT COUNT(*) FROM campaign_cleaned)
        AS cleaned_records;
		
SELECT
    Income_Band,
    COUNT(*) AS total_customers
FROM campaign_cleaned
GROUP BY Income_Band;

SELECT
    ID,
    Income,
    Income_Band,
    Total_Spend
FROM campaign_cleaned
WHERE Income_Outlier_Flag = 1
ORDER BY Income DESC;