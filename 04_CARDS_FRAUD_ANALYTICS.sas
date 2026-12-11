LIBNAME CFA'/home/u64560786/CARDS_FRAUD_ANALYTICS/SAS_OUTPUT';
RUN;

OPTIONS VALIDVARNAME= V7;
PROC IMPORT OUT = CFA.CARDS_FRAUD_DATA
DATAFILE = '/home/u64560786/CARDS_FRAUD_ANALYTICS/RAW_DATA/CARDS FRAUD ANALYTICS RAW.xlsx'
DBMS = XLSX REPLACE;
SHEET = 'CARD_FRAUD_DATA';
RUN;

PROC PRINT DATA=CFA.CARDS_FRAUD_DATA (OBS=10);
RUN;

PROC CONTENTS DATA=CFA.CARDS_FRAUD_DATA;
RUN;

PROC MEANS DATA= CFA.CARDS_FRAUD_DATA
N NMISS MIN MAX MEAN;
VAR Transaction_Amount
    Avg_Amount_30D
    Distance_Prev_Km
    Minutes_Since_Prev
    Recovered_Amount
    Customer_Age;
RUN;

PROC FREQ DATA=CFA.CARDS_FRAUD_DATA;
TABLES Region
       Card_Type
       Channel
       Home_Country
       Txn_Country
       Fraud_Flag
       Posted_Flag
       Review_Status;
RUN;

/* DATA TRANSFORMATION */

DATA CFA.CARDS_FRAUD_TRANSFORMED;
SET CFA.CARDS_FRAUD_DATA;
/* TASK 1: Amount Deviation */
Amount_Deviation = ROUND(Transaction_Amount - Avg_Amount_30D, 0.01);
/* TASK 2: Amount Multiple */
IF Avg_Amount_30D NE 0 THEN
Amount_Multiple = ROUND(Transaction_Amount / Avg_Amount_30D, 0.01);
ELSE Amount_Multiple = .;
/* TASK 3: Implied Speed */
IF Minutes_Since_Prev NE 0 THEN
Implied_Speed_Kmh = ROUND(Distance_Prev_Km / Minutes_Since_Prev * 60, 0.01);
ELSE Implied_Speed_Kmh = .;
/* TASK 4: Gross Fraud Loss */
Gross_Fraud_Loss = ROUND(Transaction_Amount * Fraud_Flag * Posted_Flag, 0.01);
RUN;

DATA CFA.CARDS_FRAUD_TRANSFORMED;
SET CFA.CARDS_FRAUD_TRANSFORMED;
LENGTH Cross_Border $15
       Time_Band $5
       Review_Flag $6
       Recovery_Rate $20;
/* TASK 5: Net Fraud Loss */
Net_Fraud_Loss = ROUND(Gross_Fraud_Loss - Recovered_Amount, 0.01);
/* TASK 6: Net Loss Share */
IF Transaction_Amount NE 0 THEN 
Net_Loss_Share = (Net_Fraud_Loss / Transaction_Amount);
ELSE Net_Loss_Share = .;
FORMAT Net_Loss_Share PERCENT8.2;
/* TASK 7A: Transaction Date */
Txn_Date = DATEPART(Transaction_Time);
FORMAT Txn_Date DDMMYY10.;
/* TASK 7B: Transaction Hour */
Txn_Hour = HOUR(Transaction_Time);
/* TASK 8: Cross Border */
IF Home_Country = Txn_Country THEN
    Cross_Border = 'Domestic';
ELSE
    Cross_Border = 'Cross-Border';
/* TASK 9: Time Band */
IF Txn_Hour IN (23, 0, 1, 2, 3, 4, 5) THEN Time_Band = 'Night';
ELSE Time_Band = 'Day';
/* TASK 10: Review Flag */
IF (Amount_Multiple >= 3 AND
   (Known_Device = 'No' OR Cross_Border = 'Cross-Border'))
    OR Implied_Speed_Kmh > 900 THEN
        Review_Flag = 'Review';
ELSE Review_Flag = 'Normal';
/* TASK 11: Recovery Rate */
IF Gross_Fraud_Loss = 0 THEN Recovery_Rate = 'Not Applicable';
ELSE Recovery_Rate = CATS(PUT(ROUND(Recovered_Amount * 100 / Gross_Fraud_Loss,0.01),8.2),'%');
RUN;

PROC PRINT DATA = CFA.CARDS_FRAUD_TRANSFORMED (OBS=10);
RUN;

/* TASK 12: SUMIFS() and COUNTIFS() Equivalent */
PROC SUMMARY DATA=CFA.CARDS_FRAUD_TRANSFORMED NWAY;
WHERE Fraud_Flag = 1
AND Posted_Flag = 1
AND Channel = 'Online';
VAR Net_Fraud_Loss;
 OUTPUT OUT=CFA.ONLINE_FRAUD_SUMMARY
        (DROP=_TYPE_ _FREQ_)
        SUM(Net_Fraud_Loss)=;
RUN;
PROC PRINT DATA=CFA.ONLINE_FRAUD_SUMMARY;
RUN;

PROC SQL;
SELECT COUNT(*) AS Total_Transactions
FROM CFA.CARDS_FRAUD_TRANSFORMED
WHERE Fraud_Flag = 1
AND Posted_Flag = 1
AND Channel = 'Online';
QUIT;

/* TASK 13: Channel-wise Fraud Analysis */
PROC SQL;
CREATE TABLE CFA.PIVOT_CHANNEL AS
SELECT
Channel,
COUNT(*) AS Total_Transactions,
SUM(Fraud_Flag) AS Total_Fraud_Transactions,
SUM(Transaction_Amount) AS Total_Transaction_Amount
FORMAT=COMMA15.2,
CALCULATED Total_Fraud_Transactions /
CALCULATED Total_Transactions * 100
AS Fraud_Frequency FORMAT=8.2
FROM CFA.CARDS_FRAUD_TRANSFORMED
GROUP BY Channel
ORDER BY Fraud_Frequency DESC;
QUIT;

/* TASK 14: Card Type-wise Fraud Loss Analysis */
PROC SQL;
CREATE TABLE CFA.PIVOT_CARD_TYPE AS
SELECT
Card_Type,
SUM(Gross_Fraud_Loss) AS Total_Gross_Fraud_Loss
FORMAT=COMMA15.2,
SUM(Recovered_Amount) AS Total_Recovered_Amount
FORMAT=COMMA15.2,
SUM(Net_Fraud_Loss) AS Total_Net_Fraud_Loss
FORMAT=COMMA15.2
FROM CFA.CARDS_FRAUD_TRANSFORMED
GROUP BY Card_Type
ORDER BY Total_Net_Fraud_Loss DESC;
QUIT;

/* Region-wise Domestic vs Cross-Border Fraud Analysis */
PROC SQL;
CREATE TABLE CFA.PIVOT_REGION_CROSSBORDER AS
SELECT
Region,
SUM(CASE WHEN Cross_Border = 'Cross-Border' THEN Fraud_Flag ELSE 0 END) AS CrossBorder_Fraud,
SUM(CASE WHEN Cross_Border = 'Domestic' THEN Fraud_Flag ELSE 0 END) AS Domestic_Fraud,
SUM(CASE WHEN Cross_Border = 'Cross-Border' THEN Net_Fraud_Loss ELSE 0 END) AS CrossBorder_Net_Loss FORMAT=COMMA15.2,
SUM(CASE WHEN Cross_Border = 'Domestic' THEN Net_Fraud_Loss ELSE 0 END) AS Domestic_Net_Loss FORMAT=COMMA15.2
FROM CFA.CARDS_FRAUD_TRANSFORMED
GROUP BY Region
ORDER BY Region;
QUIT;

/* TASK 16: Daily Fraud Analysis */
PROC SQL;
CREATE TABLE CFA.DAILY_FRAUD_ANALYSIS AS
SELECT
Txn_Date,
COUNT(*) AS Total_Transactions,
SUM(Fraud_Flag) AS Total_Fraud_Transactions,
SUM(Net_Fraud_Loss) AS Total_Net_Fraud_Loss FORMAT=COMMA15.2
FROM CFA.CARDS_FRAUD_TRANSFORMED
GROUP BY Txn_Date
ORDER BY Txn_Date;
QUIT;

/* Find the date with the highest net fraud loss */
PROC SQL OUTOBS=1;
SELECT
Txn_Date,
SUM(Net_Fraud_Loss) AS Total_Net_Fraud_Loss FORMAT=COMMA15.2
FROM CFA.CARDS_FRAUD_TRANSFORMED
GROUP BY Txn_Date
ORDER BY Total_Net_Fraud_Loss DESC;
QUIT;

/* TASK 17: Top 5 Merchant Categories by Net Fraud Loss */
PROC SQL OUTOBS=5;
SELECT
Merchant_Category,
SUM(Gross_Fraud_Loss) AS Total_Gross_Fraud_Loss FORMAT=COMMA15.2,
SUM(Recovered_Amount) AS Total_Recovered_Amount FORMAT=COMMA15.2,
SUM(Net_Fraud_Loss) AS Total_Net_Fraud_Loss FORMAT=COMMA15.2
FROM CFA.CARDS_FRAUD_TRANSFORMED
GROUP BY Merchant_Category
ORDER BY Total_Net_Fraud_Loss DESC;
QUIT;

/* TASK 18: Confusion Matrix – Review Flag vs Actual Fraud */
PROC SQL;
CREATE TABLE CFA.CM AS
SELECT
SUM(CASE WHEN Fraud_Flag=1 AND Review_Flag='Review' THEN 1 ELSE 0 END) AS TP,
SUM(CASE WHEN Fraud_Flag=0 AND Review_Flag='Review' THEN 1 ELSE 0 END) AS FP,
SUM(CASE WHEN Fraud_Flag=0 AND Review_Flag='Normal' THEN 1 ELSE 0 END) AS TN,
SUM(CASE WHEN Fraud_Flag=1 AND Review_Flag='Normal' THEN 1 ELSE 0 END) AS FN,
CALCULATED TP / (CALCULATED TP + CALCULATED FP) AS Precision FORMAT=PERCENT8.2,
CALCULATED TP / (CALCULATED TP + CALCULATED FN) AS Recall FORMAT=PERCENT8.2
FROM CFA.CARDS_FRAUD_TRANSFORMED;
QUIT;


/* | Metric              | Definition | */
/* | TP (True Positive)  | Actual fraud correctly flagged as Review. | */
/* | FP (False Positive) | Non-fraud transaction incorrectly flagged as Review. | */
/* | TN (True Negative)  | Non-fraud correctly classified as Normal. | */
/* | FN (False Negative) | Actual fraud incorrectly classified as Normal. | */
/* | Precision           | Percentage of flagged transactions that were actually fraud. | */
/* | Recall              | Percentage of actual fraud transactions successfully identified. | */




