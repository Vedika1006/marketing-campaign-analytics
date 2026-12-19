SELECT
    Income_Band,
    COUNT(*) AS Total_Customers,

    ROUND(AVG(CAST(Response AS REAL)) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(
        AVG(CAST(Response AS REAL)) /
        (SELECT AVG(CAST(Response AS REAL))
         FROM campaign_cleaned),
        2
    ) AS Response_Lift

FROM campaign_cleaned

WHERE Income_Band <> 'Unknown'

GROUP BY Income_Band

ORDER BY Response_Lift DESC;

-- Business Question 2:
-- How do responders differ from non-responders?

SELECT
    Response_Label,
    COUNT(*) AS Total_Customers,
    ROUND(AVG(CAST(Income AS REAL)), 2)
        AS Avg_Income,
    ROUND(AVG(Total_Spend), 2)
        AS Avg_Total_Spend

FROM campaign_cleaned

WHERE Income_Band <> 'Unknown'

GROUP BY Response_Label

ORDER BY Avg_Total_Spend DESC;

WITH customer_summary AS (
    SELECT
        Response,
        AVG(CAST(Income AS REAL)) AS Avg_Income,
        AVG(Total_Spend) AS Avg_Spend
    FROM campaign_cleaned
    WHERE Income_Band <> 'Unknown'
    GROUP BY Response
)

SELECT
    ROUND(
        (r.Avg_Income - n.Avg_Income)
        / n.Avg_Income * 100, 2
    ) AS Income_Increase_Pct,

    ROUND(
        (r.Avg_Spend - n.Avg_Spend)
        / n.Avg_Spend * 100, 2
    ) AS Spending_Increase_Pct

FROM customer_summary r
CROSS JOIN customer_summary n

WHERE r.Response = 1
AND n.Response = 0;

SELECT
    Response_Label,

    COUNT(*) AS Total_Customers,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Total_Spend,

    ROUND(AVG(Total_Purchases), 2)
        AS Avg_Total_Purchases,

    ROUND(AVG(Recency), 2)
        AS Avg_Recency

FROM campaign_cleaned

GROUP BY Response_Label

ORDER BY Avg_Total_Spend DESC;

-- Business Question 3:
-- Which purchasing channel performs best?

SELECT
    SUM(NumWebPurchases) AS Web_Purchases,
    SUM(NumCatalogPurchases) AS Catalog_Purchases,
    SUM(NumStorePurchases) AS Store_Purchases,
    SUM(Total_Purchases) AS Overall_Purchases

FROM campaign_cleaned;

SELECT
    ROUND(
        SUM(NumWebPurchases) * 100.0
        / SUM(Total_Purchases), 2
    ) AS Web_Pct,

    ROUND(
        SUM(NumCatalogPurchases) * 100.0
        / SUM(Total_Purchases), 2
    ) AS Catalog_Pct,

    ROUND(
        SUM(NumStorePurchases) * 100.0
        / SUM(Total_Purchases), 2
    ) AS Store_Pct

FROM campaign_cleaned;

WITH channel_summary AS (

    SELECT
        'Web' AS Channel,
        SUM(NumWebPurchases) AS Purchases
    FROM campaign_cleaned

    UNION ALL

    SELECT
        'Catalogue' AS Channel,
        SUM(NumCatalogPurchases) AS Purchases
    FROM campaign_cleaned

    UNION ALL

    SELECT
        'Store' AS Channel,
        SUM(NumStorePurchases) AS Purchases
    FROM campaign_cleaned

)

SELECT
    Channel,
    Purchases,

    ROUND(
        Purchases * 100.0 /
        (SELECT SUM(Purchases)
         FROM channel_summary), 2
    ) AS Contribution_Pct,

    RANK() OVER (
        ORDER BY Purchases DESC
    ) AS Channel_Rank

FROM channel_summary

ORDER BY Channel_Rank;

SELECT
    Response_Label,

    COUNT(*) AS Total_Customers,

    ROUND(AVG(NumWebPurchases), 2)
        AS Avg_Web_Purchases,

    ROUND(AVG(NumCatalogPurchases), 2)
        AS Avg_Catalog_Purchases,

    ROUND(AVG(NumStorePurchases), 2)
        AS Avg_Store_Purchases

FROM campaign_cleaned

GROUP BY Response_Label;

-- Business Question 4:
-- Which product category generates the highest spending?

SELECT
    SUM(MntWines) AS Wine_Spend,
    SUM(MntFruits) AS Fruit_Spend,
    SUM(MntMeatProducts) AS Meat_Spend,
    SUM(MntFishProducts) AS Fish_Spend,
    SUM(MntSweetProducts) AS Sweet_Spend,
    SUM(MntGoldProds) AS Gold_Spend,
    SUM(Total_Spend) AS Overall_Spend

FROM campaign_cleaned;

WITH product_summary AS (

    SELECT 'Wine' AS Product,
           SUM(MntWines) AS Spending
    FROM campaign_cleaned

    UNION ALL

    SELECT 'Fruits', SUM(MntFruits)
    FROM campaign_cleaned

    UNION ALL

    SELECT 'Meat', SUM(MntMeatProducts)
    FROM campaign_cleaned

    UNION ALL

    SELECT 'Fish', SUM(MntFishProducts)
    FROM campaign_cleaned

    UNION ALL

    SELECT 'Sweets', SUM(MntSweetProducts)
    FROM campaign_cleaned

    UNION ALL

    SELECT 'Gold Products', SUM(MntGoldProds)
    FROM campaign_cleaned
)

SELECT
    Product,
    Spending,

    ROUND(
        Spending * 100.0 /
        (SELECT SUM(Spending)
         FROM product_summary), 2
    ) AS Contribution_Pct,

    RANK() OVER (
        ORDER BY Spending DESC
    ) AS Product_Rank

FROM product_summary

ORDER BY Product_Rank;

SELECT
    Response_Label,
    COUNT(*) AS Total_Customers,

    ROUND(AVG(MntWines), 2) AS Avg_Wine,
    ROUND(AVG(MntFruits), 2) AS Avg_Fruits,
    ROUND(AVG(MntMeatProducts), 2) AS Avg_Meat,
    ROUND(AVG(MntFishProducts), 2) AS Avg_Fish,
    ROUND(AVG(MntSweetProducts), 2) AS Avg_Sweets,
    ROUND(AVG(MntGoldProds), 2) AS Avg_Gold

FROM campaign_cleaned

GROUP BY Response_Label;

-- Business Question 5:
-- Campaign performance by education

SELECT
    Education,

    COUNT(*) AS Total_Customers,

    SUM(CAST(Response AS INTEGER)) AS Responders,

    ROUND(AVG(CAST(Response AS REAL)) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(CAST(Income AS REAL)), 2)
        AS Avg_Income,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend

FROM campaign_cleaned

GROUP BY Education

ORDER BY Response_Rate_Pct DESC;

SELECT
    Cleaned_Marital_Status AS Marital_Status,

    COUNT(*) AS Total_Customers,

    SUM(CAST(Response AS INTEGER)) AS Responders,

    ROUND(AVG(CAST(Response AS REAL)) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend

FROM campaign_cleaned

GROUP BY Cleaned_Marital_Status

ORDER BY Response_Rate_Pct DESC;

SELECT
    Total_Children,

    COUNT(*) AS Total_Customers,

    SUM(CAST(Response AS INTEGER)) AS Responders,

    ROUND(AVG(CAST(Response AS REAL)) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend,

    ROUND(AVG(NumDealsPurchases), 2)
        AS Avg_Deal_Purchases

FROM campaign_cleaned

GROUP BY Total_Children

ORDER BY Total_Children;

-- Campaign response based on customer recency

WITH recency_segments AS (
    SELECT
        *,
        CASE
            WHEN Recency <= 25 THEN 'Recently Active'
            WHEN Recency <= 50 THEN 'Active'
            WHEN Recency <= 75 THEN 'Less Active'
            ELSE 'Inactive'
        END AS Recency_Segment
    FROM campaign_cleaned
)

SELECT
    Recency_Segment,
    COUNT(*) AS Total_Customers,
    SUM(Response) AS Responders,

    ROUND(AVG(Response) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend

FROM recency_segments

GROUP BY Recency_Segment

ORDER BY Response_Rate_Pct DESC;

WITH campaign_history AS (
    SELECT
        *,
        AcceptedCmp1 + AcceptedCmp2
        + AcceptedCmp3 + AcceptedCmp4
        + AcceptedCmp5 AS Previous_Acceptances

    FROM campaign_cleaned
)

SELECT
    Previous_Acceptances,

    COUNT(*) AS Total_Customers,

    SUM(Response) AS Responders,

    ROUND(AVG(Response) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend

FROM campaign_history

GROUP BY Previous_Acceptances

ORDER BY Previous_Acceptances;

WITH web_engagement AS (
    SELECT
        *,
        CASE
            WHEN NumWebVisitsMonth <= 3 THEN 'Low'
            WHEN NumWebVisitsMonth <= 6 THEN 'Medium'
            ELSE 'High'
        END AS Web_Engagement

    FROM campaign_cleaned
)

SELECT
    Web_Engagement,

    COUNT(*) AS Total_Customers,

    SUM(Response) AS Responders,

    ROUND(AVG(Response) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(NumWebPurchases), 2)
        AS Avg_Web_Purchases,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend

FROM web_engagement

GROUP BY Web_Engagement

ORDER BY Response_Rate_Pct DESC;

WITH rfm_scores AS (
    SELECT
        ID,
        Response,
        Recency,
        Total_Purchases,
        Total_Spend,

        CASE
            WHEN Recency <= 49 THEN 1
            ELSE 0
        END AS R_Score,

        CASE
            WHEN Total_Purchases >= 12 THEN 1
            ELSE 0
        END AS F_Score,

        CASE
            WHEN Total_Spend >= 396 THEN 1
            ELSE 0
        END AS M_Score

    FROM campaign_cleaned
),

rfm_segments AS (
    SELECT
        *,
        R_Score + F_Score + M_Score AS RFM_Score

    FROM rfm_scores
)

SELECT
    RFM_Score,

    CASE
        WHEN RFM_Score = 3 THEN 'Champions'
        WHEN RFM_Score = 2 THEN 'Promising'
        WHEN RFM_Score = 1 THEN 'Developing'
        ELSE 'Low Engagement'
    END AS Customer_Segment,

    COUNT(*) AS Total_Customers,

    SUM(Response) AS Responders,

    ROUND(AVG(Response) * 100, 2)
        AS Response_Rate_Pct,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Spend

FROM rfm_segments

GROUP BY RFM_Score

ORDER BY RFM_Score DESC;

-- Executive summary of marketing campaign

SELECT
    COUNT(*) AS Total_Customers,

    SUM(Response) AS Total_Responders,

    COUNT(*) - SUM(Response)
        AS Total_Non_Responders,

    ROUND(AVG(Response) * 100, 2)
        AS Response_Rate_Pct,

    SUM(Total_Spend) AS Overall_Spending,

    ROUND(AVG(Total_Spend), 2)
        AS Avg_Customer_Spend,

    SUM(Total_Purchases) AS Overall_Purchases,

    ROUND(AVG(Total_Purchases), 2)
        AS Avg_Customer_Purchases,

    ROUND(AVG(Income), 2)
        AS Avg_Customer_Income,

    ROUND(AVG(Recency), 2)
        AS Avg_Recency

FROM campaign_cleaned;

CREATE VIEW campaign_analytics AS

WITH customer_features AS (

    SELECT
        *,

        -- Recency segmentation
        CASE
            WHEN Recency <= 25 THEN 'Recently Active'
            WHEN Recency <= 50 THEN 'Active'
            WHEN Recency <= 75 THEN 'Less Active'
            ELSE 'Inactive'
        END AS Recency_Segment,

        -- Previous campaign engagement
        AcceptedCmp1 + AcceptedCmp2
        + AcceptedCmp3 + AcceptedCmp4
        + AcceptedCmp5 AS Previous_Acceptances,

        -- Website engagement
        CASE
            WHEN NumWebVisitsMonth <= 3 THEN 'Low'
            WHEN NumWebVisitsMonth <= 6 THEN 'Medium'
            ELSE 'High'
        END AS Web_Engagement,

        -- RFM scoring
        (
            CASE WHEN Recency <= 49
                THEN 1 ELSE 0 END
            +
            CASE WHEN Total_Purchases >= 12
                THEN 1 ELSE 0 END
            +
            CASE WHEN Total_Spend >= 396
                THEN 1 ELSE 0 END
        ) AS RFM_Score

    FROM campaign_cleaned
)

SELECT
    *,

    CASE
        WHEN RFM_Score = 3 THEN 'Champions'
        WHEN RFM_Score = 2 THEN 'Promising'
        WHEN RFM_Score = 1 THEN 'Developing'
        ELSE 'Low Engagement'
    END AS RFM_Segment

FROM customer_features;

SELECT
    ID,
    Income_Band,
    Total_Spend,
    Total_Purchases,
    Recency_Segment,
    Previous_Acceptances,
    Web_Engagement,
    RFM_Score,
    RFM_Segment,
    Response_Label

FROM campaign_analytics

LIMIT 10;
SELECT
    (SELECT COUNT(*) FROM campaign)
        AS Raw_Records,

    (SELECT COUNT(*) FROM campaign_cleaned)
        AS Cleaned_Records,

    (SELECT COUNT(*) FROM campaign_analytics)
        AS Analytics_Records;

SELECT COUNT(*) AS Total_Columns
FROM pragma_table_info('campaign_analytics');
