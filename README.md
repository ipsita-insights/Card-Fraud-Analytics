# 💳 Card Fraud Analytics

### End-to-End Data Analytics Project | Excel • SQL • Python • SAS • Power BI

An end-to-end data analytics project focused on analysing credit and debit card transactions, identifying fraudulent transaction patterns, evaluating financial losses and developing rule-based fraud detection indicators.

The project demonstrates a complete analytical workflow using Excel, SQL, Python, SAS and Power BI, from data preparation and feature engineering to analytical reporting and interactive dashboard development.

---

## 📌 Project Overview

Financial institutions process thousands of card transactions every day. Identifying suspicious transactions, monitoring fraudulent activities and minimising financial losses are important challenges in the banking and financial services industry.

This project analyses transaction-level data to identify suspicious behavioural patterns, understand fraud-related financial losses and evaluate a rule-based transaction review mechanism.

The analysis uses a synthetic dataset containing **1,000 transaction records across 250 cards**.

### Business Objectives

- Analyse transaction patterns and fraud distribution.
- Identify suspicious transaction behaviours.
- Calculate gross and net fraud losses.
- Examine transaction patterns across channels, regions and merchant categories.
- Evaluate a rule-based fraud review mechanism.
- Develop an interactive Power BI dashboard for business insights.

---

## 🛠️ Tools & Technologies

| Technology | Purpose |
|---|---|
| Microsoft Excel | Data cleaning, feature engineering and preliminary analysis |
| SQL Server | Data transformation, CTEs, aggregations and analytical queries |
| Python | Exploratory Data Analysis, feature engineering and evaluation |
| SAS | Data processing, statistical summaries and analytical queries |
| Power BI | Interactive dashboard development and reporting |

### Python Libraries

- Pandas
- NumPy
- Matplotlib
- Seaborn
- Scikit-learn

---

## 📂 Project Structure

```text
card-fraud-analytics/
│
├── README.md
│
├── Excel/
├── SQL/
├── Python/
├── SAS/
├── PowerBI/
├── Dashboard_Screenshots/
└── Documentation/
```

---

## 📊 Dataset Description

The dataset contains synthetic payment-card transaction information.

| Dataset Information | Details |
|---|---|
| Total Transactions | 1,000 |
| Unique Cards | 250 |
| Original Features | 22 |
| Derived Features | 12 |
| Target Variable | Fraud_Flag |
| Transaction-Level Analysis | Yes |

### Important Dataset Features

- Transaction_ID
- Card_ID
- Transaction_Time
- Transaction_Amount
- Avg_Amount_30D
- Merchant_Category
- Channel
- Home_Country
- Txn_Country
- Card_Present
- Known_Device
- Distance_Prev_Km
- Minutes_Since_Prev
- Txns_Last_Hour
- Failed_Auth_24H
- Fraud_Flag
- Posted_Flag
- Recovered_Amount

A detailed explanation of all original and derived fields is available in the Data Dictionary.

---

## 🔍 Project Workflow

### 1. Excel – Data Preparation & Analysis

- Initial dataset inspection.
- Data preparation and calculated columns.
- Transaction behaviour analysis.
- Fraud-related financial calculations.
- Channel-wise and regional analysis.
- Merchant category analysis.
- Detection performance calculations.

### 2. SQL – Data Transformation & Analysis

- Database and table preparation.
- Schema inspection.
- Common Table Expressions (CTEs).
- Feature engineering using SQL.
- Fraud loss calculations.
- Channel-wise analysis.
- Card-type and regional analysis.
- Daily fraud analysis.
- Top five merchant categories.
- Confusion matrix calculations.

### 3. Python – Exploratory Data Analysis

- Data loading using Pandas.
- Dataset structure and data quality checks.
- Missing-value and duplicate analysis.
- Feature engineering.
- Transaction behaviour analysis.
- Fraud distribution analysis.
- Channel, card type and regional aggregations.
- Data visualisation.
- Confusion matrix evaluation.

### 4. SAS – Statistical Data Processing

- PROC IMPORT.
- PROC CONTENTS.
- PROC PRINT.
- PROC MEANS.
- PROC FREQ.
- DATA step transformations.
- PROC SUMMARY.
- PROC SQL.
- Fraud analysis and evaluation.

### 5. Power BI – Interactive Dashboard

Developed a five-page interactive Power BI report.

---

## 📈 Power BI Dashboard

The dashboard consists of five analytical pages.

| Page | Description |
|---|---|
| 01. Cover Page | Project introduction |
| 02. Executive Overview | Overall transaction and fraud performance |
| 03. Fraud Loss Analysis | Fraud-related financial loss and recovery analysis |
| 04. Fraud Behaviour & Patterns | Analysis of suspicious transaction behaviour |
| 05. Detection Performance | Evaluation of the rule-based review mechanism |

## 📊 Power BI Dashboard Preview

The interactive Power BI dashboard provides descriptive insights into card transaction patterns, fraudulent activities, financial losses, suspicious transaction behaviour and rule-based detection performance.

### 1. Cover Page

Introduces the Card Fraud Analytics project and its analytical scope.

![Dashboard Cover Page](./01_Cover%20page.png)

### 2. Executive Overview

Provides an overview of transaction volume, fraud distribution, card activity and key fraud-related performance indicators.

![Executive Overview](./02_Ececutive_Overview.png)

### 3. Fraud Loss Analysis

Examines gross fraud losses, net fraud losses, recovered amounts and financial exposure across different transaction dimensions.

![Fraud Loss Analysis](./03_Fraud_Loss_Analysis.png)

### 4. Fraud Behaviour & Patterns

Explores suspicious transaction behaviour, cross-border activities, transaction channels, merchant categories and behavioural indicators associated with potentially fraudulent transactions.

![Fraud Behaviour and Patterns](./04_Fraud_behaviour_%26_patterns.png)

### 5. Detection Performance

Evaluates the rule-based transaction review mechanism using a confusion matrix, precision, recall and F1-score to understand its effectiveness in identifying fraudulent transactions.

![Detection Performance](./05_Detection_Performance.png)

The dashboard provides descriptive and rule-based analytical insights into historical transaction patterns. The review mechanism is heuristic-based and should not be interpreted as a trained machine-learning fraud detection model.

### 🔗 Explore Project Resources

- 📊 [Download Power BI Dashboard (.pbix)](./05_CARD_FRAUD_ANALYTICS.pbix)
- 📄 [View Project Documentation (PDF)](./Card_Fraud_Analytics_Project_Documentation.pdf)
- 📘 [View Data Dictionary (Excel)](./Card_Fraud_Analytics_Data_Dictionary.xlsx)
- 🖼️ [Explore All Dashboard Screenshots](.)

---

---

## ⚙️ Feature Engineering

The project includes 12 derived analytical features.

| Feature | Description |
|---|---|
| Txn_Date | Extracted transaction date |
| Txn_Hour | Transaction hour |
| Cross_Border | Domestic or cross-border transaction classification |
| Amount_Deviation | Difference between transaction amount and 30-day average |
| Amount_Multiple | Transaction amount relative to 30-day average |
| Implied_Speed_Kmh | Estimated travel speed between consecutive transactions |
| Gross_Fraud_Loss | Posted fraud transaction amount |
| Net_Fraud_Loss | Gross fraud loss after recovery |
| Net_Loss_Share | Net fraud loss as a percentage of transaction amount |
| Time_Band | Day or Night classification |
| Review_Flag | Rule-based transaction review indicator |
| Recovery_Rate | Percentage of gross fraud loss recovered |

### Rule-Based Review Mechanism

A transaction is flagged for review when:

- Amount_Multiple ≥ 3 AND (Known_Device = No OR Cross_Border = Cross-Border)

OR

- Implied_Speed_Kmh > 900

Otherwise, the transaction is classified as Normal.

**Note:** Review_Flag is a rule-based screening indicator, not a trained machine-learning prediction.

---

## 📉 Detection Performance

The rule-based review mechanism was evaluated against the known Fraud_Flag outcome.

| Metric | Result |
|---|---:|
| True Positive | 87 |
| True Negative | 793 |
| False Positive | 107 |
| False Negative | 13 |
| Precision | 44.85% |
| Recall | 87.00% |
| F1-Score | 59.18% |

These metrics represent the saved notebook evaluation results.

---

## 📁 Repository Contents

| Folder | Contents |
|---|---|
| Excel | Raw and processed Excel datasets and data dictionary |
| SQL | SQL Server scripts |
| Python | Jupyter Notebook |
| SAS | SAS programming file |
| PowerBI | Interactive Power BI dashboard |
| Dashboard_Screenshots | Dashboard page screenshots |
| Documentation | Detailed project documentation |

---

## 📖 Documentation

For detailed information, refer to:

- **Data Dictionary:** Field definitions, data types and transformation logic.
- **Project Documentation:** Complete project methodology, technical implementation and analytical workflow.

---

## ⚠️ Limitations

- The dataset is synthetic and contains a limited number of transaction records.
- The review mechanism is rule-based rather than a trained machine-learning model.
- The results should not be generalised to real-world banking transactions.
- Extreme implied-speed values require additional data validation.
- The project is intended for educational and portfolio demonstration purposes.

---

## 🎯 Key Learning Outcomes

- End-to-end data analytics workflow.
- Data cleaning and feature engineering.
- SQL-based analytical problem solving.
- Python exploratory data analysis.
- SAS data processing and statistical summaries.
- Fraud-related financial analysis.
- Rule-based detection evaluation.
- Power BI dashboard development.
- Business-oriented data storytelling.

---

## 👩‍💻 Author

**Ipsita Rani**

Integrated B.Tech–M.Tech Biotechnology | Data Analytics

Skills: Excel | SQL | Python | SAS | Power BI

---

⭐ If you find this project interesting, feel free to explore the repository.
