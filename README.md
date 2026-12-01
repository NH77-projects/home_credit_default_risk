# Home Credit Default Risk Analysis

## Project Overview

This project explores borrower characteristics, previous credit activity, and historical financial behavior to better understand the factors associated with loan default risk. By using PostgreSQL dataset transformation, analysis of relational data, investigation of borrower behavior, and the characteristics that are correlated to the default rate are identified.

The analysis not only focuses on individual borrower characteristics but also on the relationship between multiple variables. By joining multiple tables the project aims to better understand borrower risk.

### Project Objectives
 - Data validation and transformation
 - Analysis of borrower demographics, financial characteristics, and credit history
 - Exploration of relationship between previous and current repayments
 - Comparison of default rates across various borrower segments
 - Identification of key finsings

###  Dataset Description

**Source:** [Home Credit Default Risk - Kaggle](https://www.kaggle.com/competitions/home-credit-default-risk)

The dataset contains information regarding loan applicants, their current loan applications, and their previous financial activity.

#### The main target variables are:
- TARGET - where it shows whether a borrower had difficulties with payment (1) or did not (0).
- SK_ID_CURR - Unique ID for each current loan applicant.
  
#### The main tables for the analysis include:
- application_train - includes borrower and current loan application information, alongside target variable
- previous_application - historical loan applications, their outcomes, requested and granted credit amounts, down payment information, and etc.
- bureau - borrowers' previous credits reported by other financial institutions
- bureau_balance - monthly balance information associated with previous credits
The analysis is organized around the relationship between the main application dataset and historical records associated with each borrower.

#### Tools Used
- PostgreSQL: Data cleaning, validation, transformation, querying, and exploratory analysis.
- pgAdmin: PostgreSQL database management and query execution.
- DBeaver: Database connection and data import.
- GitHub: Version control and project documentation.
- Power BI: Intended for further data visualization and reporting.

## Project Workflow

The project follows a structured analytical workflow:

### 1. Data Import and Preparation
   - Import raw CSV datasets into PostgreSQL using DBeaver
   - Inspect table structures, column names, and data types.
   - Prepare structured tables for analysis.
### 2. Data Validation and Cleaning
   - Check for duplicate records.
   - Investigate missing values.
   - Review data types and inconsistent values.
   - Standardize selected fields where necessary.
   - Prepare staging tables for subsequent analysis.
### 3. Exploratory Data Analysis  and Demographic and Financial Analysis
   - Examine the distribution of borrower and loan characteristics.
   - Calculate default rates across different categories.
   - Identify initial patterns and potential risk indicators.
### 4. Segmented and Historical Analysis
   - Compare default rates across borrower groups.
   - Investigate historical credit activity.
   - Aggregate records at borrower level where necessary.
   - Examine relationships between multiple variables.
### 5. Reporting
   - Including comments regarding the findings of analysis.

## SQL Analysis

The SQL work is divided into analytical sections, each focusing on a different aspect of borrower risk.

### 1. [Data Validation and Cleaning](SQL/1_data_validation_and_cleaning.sql)

The initial stage focuses on preparing the raw application data for analysis.

Key tasks include:
- Inspecting the dataset structure and column types.
- Checking for duplicate records.
- Identifying and evaluating missing values.
- Reviewing categorical and numerical variables.
- Creating a structured staging table containing selected analytical fields.

### 2. [Exploratory Data Analysis and Demographic and Financial Analysis](SQL/2_eda_demographic_analysis.sql)

This section establishes an overall understanding of the dataset and its target variable, and investigates how borrower characteristics and financial circumstances relate to default risk.

The analysis examines:
- Overall default distribution.
- Loan contract types.
- Borrower characteristics.
- Income and credit amount distributions.
- Employment-related variables.
- Default rates across different borrower segments.

The analysis also includes comparisons across:
- Gender.
- Education level.
- Income groups.
- Credit amount groups.
- Loan contract types.
- Regional ratings.
- Employment-related characteristics.

Rather than relying exclusively on overall averages, borrowers are divided into groups to examine differences in default rates.For selected financial variables, quintiles are used to compare the lowest 20% through the highest 20% of borrowers.

#### KEY FINDINGS: 
##### I. Individual values' association with default risk includes:
- STRONG association: Occupation Type, Education, Employment Duration
- Moderate association: Gender, Income Type, Region Rating
- Weak association: Car Ownership, Real Estate Ownership, Count of Children, Count of Family Members, Suite Type, Income Amount
- Weak standalone association (recommended for multivariable analysis): Credit Amount, Annuity Amount, Goods Price

##### II. Multi-variable analysis:
- Across all multivariable analyses, borrowers in the highest income quintile consistently
exhibit the lowest default rates, even when associated with larger loans, higher annuity payments,
or more expensive financed goods.
- The relationships between income and both credit amount and goods price display a
bell-shaped pattern, with default rates generally peaking in the middle quintiles 
before declining in the higher quintiles.
- The relationship between income and loan annuity follows a similar non-linear pattern,
although the trend is less consistent across income groups.
- Education remains one of the strongest and most consistent predictors of default risk.
Its association with lower default rates persists even after accounting for employment duration and occupation type.

### 3. [Bureau Analysis](SQL/3_eda_bureau_analysis.sql)

The project also incorporates the bureau dataset to investigate borrowers' historical credit records reported by other financial institutions.

This section extends the analysis beyond current applications by examining external credit history and its potential relationship with repayment outcomes.

Further bureau-related analysis can be expanded alongside the remaining historical datasets.

### 4. [History Analysis](SQL/4_eda_history_analysis.sql)

This section explores the relationship between previous loan applications and current repayment outcomes using the previous_application dataset.

The analysis focuses on:
- Previous contract types and application outcomes.
- Previous credit refusals.
- Requested versus granted credit amounts.
- Borrower-level credit approval patterns.
- Down payment behavior.
- Relationships between down payments, credit amounts, income levels, and default rates.

Historical application records are aggregated at borrower level when necessary before being joined to the main application dataset. This helps avoid counting borrowers multiple times when calculating default rates.

#### KEY FINDINGS: 
##### I. Previous application outcomes
- More than half of previous applications were approved.
- Around 18% canceled, while 17% refused.
- Majority of application were either Cash Loans(45%) or Consumer Loans(44%)

##### II. Previous credit refusals
- Borrowers with at least one previously refused application had a default rate of 10.32%, compared with 7.07% among borrowers without previous refusals.
- Borrowers without previous applications had the lowest observed default rate at 5.96%.This suggests that previous credit rejection history may provide additional information about borrower risk.

##### III. Requested versus granted credit
- Approximately 39% of previous applications received the full requested amount, 39% received a higher amount, and 21% received a lower amount.
- At borrower level, borrowers whose total granted credit exceeded their total requested amount had a default rate of 8.83%, compared with 6.71% among borrowers whose total granted credit was lower.

##### IV. Down payment behavior
- Borrowers with no down payment information had a default rate of 9.26%, while borrowers with higher average down payment rates had a default rate of 5.95%.
- The relationship between higher average down payments and lower default rates remained visible across different credit amount and income groups.
- This suggests that down payment behavior may provide additional insight into borrower financial capacity and credit risk.

Note: Missing down payment information and having no down payment are treated as separate categories in the analysis.


## SQL Techniques Applied

### Throughout the project, I use a range of PostgreSQL techniques, including:
- SELECT, WHERE, ORDER BY - Data retrieval and filtering
- Aggregate functions - Calculating counts, averages, totals, and default rates
- GROUP BY and HAVING - Segmenting borrowers and filtering aggregated results
- CASE WHEN - Creating analytical categories and conditional classifications
- INNER JOIN and LEFT JOIN - Combining related datasets
- Common Table Expressions (CTEs) - Structuring complex analytical queries
- Various Window functions - Calculating rankings, distributions, and cumulative metrics

Note: An important part of the analysis involves choosing the correct level of aggregation. Historical datasets often contain multiple records for the same borrower, so borrower-level summaries are created before joining them to the main application table when the objective is to calculate borrower default rates.

## Key Analytical Observations

The analysis highlights several patterns worth investigating further:
- Previous credit refusals are associated with higher observed default rates.
- Borrowers with higher average down payment rates generally exhibit lower default rates.
- The relationship between down payment behavior and default risk remains visible across different income and credit amount groups.
- Higher total granted credit relative to requested credit is associated with a higher observed default rate in the borrower-level comparison.
- Individual borrower characteristics do not necessarily explain default risk on their own; combining variables provides a more informative picture.

These findings describe associations within the dataset. They should not be interpreted as proof of causation or as a standalone credit-scoring model.

## Project Structure:

```text
Home-Credit-Default-Risk/
│
├── README.md
│
├── SQL/
│   ├── Source of Data/
│   │   └── 01_data_source/
│   │
│   ├── Data Validation and Cleaning/
│   │   └── 1_data_validation_and_cleaning.sql
│   │
│   ├── Exploratory Data Analysis and Demographic and Financial Analysis/
│   │   └── 2_eda_demographic_analysis.sql
│   │
│   ├── Bureau Analysis/
│   │   └── 3_eda_bureau_analysis.sql
│   │
│   └── History Analysis/
│       └── 4_eda_history_analysis.sql
```

## Limitations and Considerations:

- The analysis is based on historical data and does not establish causal relationships.
- Some variables contain missing values, which may affect the interpretation of certain groups.
- Historical datasets can contain multiple records per borrower, requiring careful aggregation before joining.
- Default rates should be interpreted alongside the number of borrowers in each segment.
- Observed patterns are specific to the dataset and should not automatically be generalized to other lending environments.
- The project is an exploratory credit-risk analysis, not a production-ready credit-scoring system.

## Future Development

Further development of the project can include:
- Expanding the analysis to bureau_balance, POS_CASH_balance, installments_payments, and credit_card_balance.
- Investigating repayment behavior, overdue installments, credit utilization, and historical balance patterns.
- Combining additional historical variables to investigate more complex borrower risk patterns.
- Developing interactive Power BI reports to communicate the findings.
- Exploring more advanced analytical methods and borrower-level risk indicators.

## Conclusion

This project demonstrates the use of PostgreSQL to transform raw relational data into structured analytical outputs and investigate patterns associated with loan default.

By combining borrower characteristics with previous credit activity, the analysis moves beyond basic descriptive statistics and explores how different aspects of a borrower's financial history relate to repayment outcomes.

The project has also provided practical experience with relational database management, data cleaning, complex SQL queries, multi-table analysis, aggregation, and business-oriented interpretation.

 
