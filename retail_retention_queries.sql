
-- QUESTION 1 & 5: Customer Segmentation Architecture
-- Builds the core logic defining customer tiers and tracking variables
SELECT 
    `Customer ID`,
    Age,
    Gender,
    Location,
    Category,
    Season,
    `Payment Method`,
    `Purchase Amount (USD)`,
    Value_Tier,
    Promo_Dependency_Score,
    Satisfaction_Flag,
    CASE 
        WHEN Value_Tier = 'High Value' AND Promo_Dependency_Score = 0 THEN 'Organic Loyal'
        WHEN Value_Tier = 'High Value' AND Promo_Dependency_Score = 1 THEN 'Promo-Driven High Value'
        WHEN Promo_Dependency_Score = 1 AND Value_Tier IN ('Medium Value', 'Low Value') THEN 'Bargain Hunter'
        WHEN Value_Tier = 'Low Value' AND Satisfaction_Flag = 0 THEN 'At-Risk Low Value'
        ELSE 'Standard Customer'
    END AS Customer_Segment
FROM df;

-- QUESTION 2 & 3: Revenue & Behavioral Metrics Breakdown
-- Evaluates transaction averages, promo reliance, and geographic performance
SELECT 
    Customer_Segment,
    COUNT(`Customer ID`) AS Customer_Count,
    ROUND(AVG(`Purchase Amount (USD)`), 2) AS Avg_Spend,
    ROUND(AVG(Promo_Dependency_Score) * 100, 1) AS Promo_Reliance_Pct,
    ROUND(AVG(Satisfaction_Flag) * 100, 1) AS High_Satisfaction_Pct,
    Location AS Top_Location
FROM (
    SELECT *,
        CASE 
            WHEN Value_Tier = 'High Value' AND Promo_Dependency_Score = 0 THEN 'Organic Loyal'
            WHEN Value_Tier = 'High Value' AND Promo_Dependency_Score = 1 THEN 'Promo-Driven High Value'
            WHEN Promo_Dependency_Score = 1 AND Value_Tier IN ('Medium Value', 'Low Value') THEN 'Bargain Hunter'
            WHEN Value_Tier = 'Low Value' AND Satisfaction_Flag = 0 THEN 'At-Risk Low Value'
            ELSE 'Standard Customer'
        END AS Customer_Segment
    FROM df
)
GROUP BY Customer_Segment
ORDER BY Customer_Count DESC;

-- QUESTION 4: Product Category Entry vs Retention Analysis
-- Evaluates inventory traction relative to customer groupings
SELECT 
    Customer_Segment,
    Category,
    COUNT(Category) AS Category_Purchase_Count,
    ROUND(AVG(`Purchase Amount (USD)`), 2) AS Avg_Category_Spend
FROM (
    SELECT *,
        CASE 
            WHEN Value_Tier = 'High Value' AND Promo_Dependency_Score = 0 THEN 'Organic Loyal'
            WHEN Value_Tier = 'High Value' AND Promo_Dependency_Score = 1 THEN 'Promo-Driven High Value'
            WHEN Promo_Dependency_Score = 1 AND Value_Tier IN ('Medium Value', 'Low Value') THEN 'Bargain Hunter'
            WHEN Value_Tier = 'Low Value' AND Satisfaction_Flag = 0 THEN 'At-Risk Low Value'
            ELSE 'Standard Customer'
        END AS Customer_Segment
    FROM df
)
GROUP BY Customer_Segment, Category
ORDER BY Customer_Segment, Category_Purchase_Count DESC;
