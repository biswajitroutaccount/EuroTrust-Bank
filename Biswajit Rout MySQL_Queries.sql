CREATE DATABASE eurotrust_bank;
USE eurotrust_bank;

CREATE TABLE bank_churn (
    CustomerId BIGINT,
    Surname VARCHAR(100),
    CreditScore INT,
    Geography VARCHAR(50),
    Gender VARCHAR(20),
    Age INT,
    Tenure INT,
    Balance DECIMAL(15,2),
    NumOfProducts INT,
    HasCrCard TINYINT,
    IsActiveMember TINYINT,
    EstimatedSalary DECIMAL(15,2),
    Exited TINYINT
);

-- Update the path to match your MySQL secure_file_priv location.
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Bank_Churn.csv'
INTO TABLE bank_churn
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- =========================
-- DATA VALIDATION
-- =========================
SELECT COUNT(*) AS Total_Customers FROM bank_churn;
SELECT * FROM bank_churn LIMIT 10;

SELECT
SUM(CustomerId IS NULL) AS CustomerId_Nulls,
SUM(Surname IS NULL) AS Surname_Nulls,
SUM(CreditScore IS NULL) AS CreditScore_Nulls,
SUM(Geography IS NULL) AS Geography_Nulls,
SUM(Gender IS NULL) AS Gender_Nulls,
SUM(Age IS NULL) AS Age_Nulls,
SUM(Tenure IS NULL) AS Tenure_Nulls,
SUM(Balance IS NULL) AS Balance_Nulls,
SUM(NumOfProducts IS NULL) AS NumOfProducts_Nulls,
SUM(HasCrCard IS NULL) AS HasCrCard_Nulls,
SUM(IsActiveMember IS NULL) AS IsActiveMember_Nulls,
SUM(EstimatedSalary IS NULL) AS EstimatedSalary_Nulls,
SUM(Exited IS NULL) AS Exited_Nulls
FROM bank_churn;

-- =========================
-- Q6 OVERALL CHURN RATE
-- =========================
SELECT
COUNT(*) AS Total_Customers,
SUM(Exited) AS Churned_Customers,
COUNT(*)-SUM(Exited) AS Retained_Customers,
ROUND(SUM(Exited)/COUNT(*)*100,2) AS Churn_Rate,
ROUND((COUNT(*)-SUM(Exited))/COUNT(*)*100,2) AS Retention_Rate
FROM bank_churn;

SELECT
Geography,
COUNT(*) AS Customers,
SUM(Exited) AS Churned_Customers,
COUNT(*)-SUM(Exited) AS Retained_Customers,
ROUND(SUM(Exited)/COUNT(*)*100,2) AS Churn_Rate
FROM bank_churn
GROUP BY Geography
ORDER BY Churn_Rate DESC;

-- =========================
-- Q7 ATTRIBUTE ANALYSIS
-- =========================

SELECT NumOfProducts,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY NumOfProducts
ORDER BY NumOfProducts;

SELECT IsActiveMember,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY IsActiveMember;

SELECT Gender,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY Gender;

SELECT Geography,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY Geography;

SELECT
CASE
WHEN Age<25 THEN '<25'
WHEN Age BETWEEN 25 AND 34 THEN '25-34'
WHEN Age BETWEEN 35 AND 44 THEN '35-44'
WHEN Age BETWEEN 45 AND 54 THEN '45-54'
WHEN Age BETWEEN 55 AND 64 THEN '55-64'
ELSE '65+'
END AS Age_Band,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY Age_Band
ORDER BY MIN(Age);

-- =========================
-- Q8 RISK SEGMENTATION
-- =========================

WITH risk AS (
SELECT *,
CASE
WHEN NumOfProducts>=3
 OR (IsActiveMember=0 AND Age BETWEEN 45 AND 64)
THEN 'High'
WHEN NumOfProducts=1
 OR IsActiveMember=0
THEN 'Medium'
ELSE 'Low'
END AS RiskTier
FROM bank_churn
)
SELECT
RiskTier,
COUNT(*) Customers,
ROUND(COUNT(*)/(SELECT COUNT(*) FROM bank_churn)*100,2) Customer_Share_Pct,
ROUND(SUM(Balance),2) Total_Balance
FROM risk
GROUP BY RiskTier;

WITH risk AS (
SELECT *,
CASE
WHEN NumOfProducts>=3
 OR (IsActiveMember=0 AND Age BETWEEN 45 AND 64)
THEN 'High'
WHEN NumOfProducts=1
 OR IsActiveMember=0
THEN 'Medium'
ELSE 'Low'
END AS RiskTier
FROM bank_churn
)
SELECT *
FROM risk
WHERE RiskTier='High';

-- =========================
-- Q9 PRODUCTS VS CHURN
-- =========================
SELECT
NumOfProducts,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate,
ROUND(AVG(Balance),2) Avg_Balance
FROM bank_churn
GROUP BY NumOfProducts
ORDER BY NumOfProducts;

-- =========================
-- Q10 ACTIVE VS INACTIVE
-- =========================
SELECT
CASE WHEN IsActiveMember=1 THEN 'Active'
ELSE 'Inactive' END AS Member_Status,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate,
ROUND(SUM(Balance),2) Total_Balance
FROM bank_churn
GROUP BY Member_Status;

SELECT
COUNT(*) AS Early_Warning_Customers,
ROUND(SUM(Balance),2) AS Balance_At_Risk
FROM bank_churn
WHERE IsActiveMember=0
AND Exited=0;

-- =========================
-- EXTRA DASHBOARD QUERIES
-- =========================

SELECT Geography, AVG(Balance) Avg_Balance
FROM bank_churn
GROUP BY Geography;

SELECT Gender, AVG(CreditScore) Avg_CreditScore
FROM bank_churn
GROUP BY Gender;

SELECT
CASE
WHEN Balance=0 THEN 'Zero'
WHEN Balance<50000 THEN 'Low'
WHEN Balance<100000 THEN 'Medium'
ELSE 'High'
END Balance_Tier,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY Balance_Tier;

SELECT Tenure,
COUNT(*) Customers,
SUM(Exited) Churned,
ROUND(SUM(Exited)/COUNT(*)*100,2) Churn_Rate
FROM bank_churn
GROUP BY Tenure
ORDER BY Tenure;
