CREATE DATABASE DATA;
USE DATA;

SELECT * FROM INFORMATION_SCHEMA.columns WHERE TABLE_NAME  = 'Card_Fraud_Data';
--====================== DATA TRANSFORMATION ======================--
WITH CTE1 AS
(SELECT
Transaction_ID,
Card_ID,
Transaction_Time,
-- TASK 7: Transaction Date
CAST(Transaction_Time AS DATE) AS Txn_Date,
-- TASK 7: Transaction Hour
DATEPART(HOUR, Transaction_Time) AS Txn_Hour,
Region,
Card_Type,
Transaction_Amount,
Avg_Amount_30D,
Merchant_Category,
Channel,
Home_Country,
Txn_Country,
-- TASK 8: Cross Border
CASE
    WHEN Home_Country = Txn_Country THEN 'Domestic'
    ELSE 'Cross-Border'
END AS Cross_Border,
Card_Present,
Known_Device,
Distance_Prev_Km,
Minutes_Since_Prev,
Txns_Last_Hour,
Failed_Auth_24H,
Posted_Flag,
Fraud_Flag,
Recovered_Amount,
Customer_Age,
Review_Status,
-- TASK 1: Amount Deviation
ROUND(Transaction_Amount - Avg_Amount_30D, 2) AS Amount_Deviation,
-- TASK 2: Amount Multiple
ROUND(Transaction_Amount / NULLIF(Avg_Amount_30D, 0),2) AS Amount_Multiple,
-- TASK 3: Implied Speed
ROUND(Distance_Prev_Km * 60.0 / NULLIF(Minutes_Since_Prev, 0),2) AS Implied_Speed_Kmh,
-- TASK 4: Gross Fraud Loss
ROUND(Transaction_Amount * Fraud_Flag * Posted_Flag, 2) AS Gross_Fraud_Loss
FROM Card_Fraud_Data
),
CTE2 AS
(SELECT
*,
-- TASK 5: Net Fraud Loss
ROUND(Gross_Fraud_Loss - Recovered_Amount, 2) AS Net_Fraud_Loss,
-- TASK 6: Net Loss Share
FORMAT((Gross_Fraud_Loss - Recovered_Amount)/ NULLIF(Transaction_Amount, 0),'P2') AS Net_Loss_Share,
-- TASK 9: Time Band
CASE
    WHEN Txn_Hour IN (23, 0, 1, 2, 3, 4, 5) THEN 'Night'
    ELSE 'Day'
END AS Time_Band
FROM CTE1
),
CTE3 AS
(SELECT
*,
-- TASK 10: Review Flag
CASE
    WHEN (Amount_Multiple >= 3 AND (Known_Device = 'No' OR Cross_Border = 'Cross-Border')) OR Implied_Speed_Kmh > 900
    THEN 'Review'
    ELSE 'Normal'
END AS Review_Flag
FROM CTE2
)
-- TASK 11: Recovery Rate
SELECT
*,
CASE
    WHEN Gross_Fraud_Loss = 0 THEN 'Not Applicable'
    ELSE CONCAT(CAST(ROUND(Recovered_Amount * 100.0 / Gross_Fraud_Loss, 2)AS VARCHAR(20)),'%')
    END AS Recovery_Rate
INTO CARDS_FRAUD_TRANSFORMED
FROM CTE3;

SELECT * FROM CARDS_FRAUD_TRANSFORMED;

--TASK 12: Calculate the total Net Fraud Loss and number of transactions where: Fraud_Flag = 1 Posted_Flag = 1 Channel = 'Online'--
SELECT
SUM(Net_Fraud_Loss) AS Total_Net_Fraud_Loss,
COUNT(Transaction_ID) AS Total_Transactions
FROM CARDS_FRAUD_TRANSFORMED
WHERE Fraud_Flag = 1
  AND Posted_Flag = 1
  AND Channel = 'Online';

--TASK 13: PIVOT_CHANNEL--
SELECT
Channel,
COUNT(Transaction_ID) AS Total_Transactions,
SUM(Fraud_Flag) AS Total_Fraud_Transactions,
FORMAT(SUM(Transaction_Amount),'C2','en-IN') AS Total_Transaction_Amount,
ROUND(SUM(Fraud_Flag) * 100.0 / COUNT(Transaction_ID),2) AS Fraud_Frequency
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY Channel
ORDER BY Fraud_Frequency DESC;

--TASK 14: PIVOT_CARD_TYPE
SELECT
Card_Type,
FORMAT(SUM(Gross_Fraud_Loss),'C2','en-IN') AS Total_Gross_Fraud_Loss,
FORMAT(SUM(Recovered_Amount),'C2','en-IN') AS Total_Recovered_Amount,
FORMAT(SUM(Net_Fraud_Loss),'C2','en-IN') AS Total_Net_Fraud_Loss
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY Card_Type
ORDER BY Total_Net_Fraud_Loss DESC;

--TASK 15: PIVOT_REGION
SELECT
Region,
SUM(CASE
        WHEN Cross_Border = 'Cross-Border'
        THEN Fraud_Flag ELSE 0
END) AS CrossBorder_Fraud,
SUM(CASE
        WHEN Cross_Border = 'Domestic'
        THEN Fraud_Flag ELSE 0
END) AS Domestic_Fraud,
SUM(CASE
        WHEN Cross_Border = 'Cross-Border'
        THEN Net_Fraud_Loss ELSE 0
END) AS CrossBorder_Net_Loss,
SUM(CASE
        WHEN Cross_Border = 'Domestic'
        THEN Net_Fraud_Loss ELSE 0
END) AS Domestic_Net_Loss
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY Region
ORDER BY Region;

--TASK 16: DAILY FRAUD ANALYSIS
SELECT
Txn_Date,
COUNT(Transaction_ID) AS Total_Transactions,
SUM(Fraud_Flag) AS Total_Fraud_Transactions,
FORMAT(SUM(Net_Fraud_Loss),'C2','en-IN') AS Total_Net_Fraud_Loss
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY Txn_Date
ORDER BY Txn_Date;

--Date with the highest net fraud loss
SELECT TOP 1
Txn_Date,
SUM(Fraud_Flag) AS Total_Fraud_Transactions,
SUM(Net_Fraud_Loss) AS Total_Net_Fraud_Loss
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY Txn_Date
ORDER BY Total_Net_Fraud_Loss DESC;

--TASK 17: PIVOT_Top 5 Merchant Categories
SELECT TOP 5
Merchant_Category,
FORMAT(SUM(Gross_Fraud_Loss),'C2','en-IN') AS Total_Gross_Fraud_Loss,
FORMAT(SUM(Recovered_Amount),'C2','en-IN') AS Total_Recovered_Amount,
FORMAT(SUM(Net_Fraud_Loss),'C2','en-IN') AS Total_Net_Fraud_Loss
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY Merchant_Category
ORDER BY Total_Net_Fraud_Loss DESC;

--TASK 18 Confusion Matrix – Review Flag vs Fraud Flag
SELECT
Review_Flag,
Fraud_Flag,
COUNT(Transaction_ID) AS Total_Transactions
FROM CARDS_FRAUD_TRANSFORMED
GROUP BY
Review_Flag,
Fraud_Flag
ORDER BY
Review_Flag,
Fraud_Flag;
 --CALCULATE PRECISION AND RECALL
WITH Confusion AS
(SELECT
SUM(CASE
        WHEN Review_Flag = 'Review' AND Fraud_Flag = 1 THEN 1 ELSE 0
END) AS TP,
SUM(CASE
        WHEN Review_Flag = 'Review' AND Fraud_Flag = 0 THEN 1 ELSE 0
END) AS FP,
SUM(CASE
        WHEN Review_Flag = 'Normal' AND Fraud_Flag = 0 THEN 1 ELSE 0
END) AS TN,
SUM(CASE
        WHEN Review_Flag = 'Normal' AND Fraud_Flag = 1 THEN 1 ELSE 0
END) AS FN
FROM CARDS_FRAUD_TRANSFORMED)
SELECT
    TP,
    FP,
    TN,
    FN,
FORMAT(TP * 1.0/ NULLIF(TP + FP, 0),'P2') AS Precision,
FORMAT(TP * 1.0/ NULLIF(TP + FN, 0),'P2') AS Recall
FROM Confusion;