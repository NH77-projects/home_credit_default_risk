-- ===========================================================
-- 4. History Analysis
-- ===========================================================

/* Key Findings:

1. Previous Application Outcomes
	- More than half of previous applications were approved
	- Around 19% were canceled, while 17% refused
	- Majority of previous applications were either Cash Loans or Consumer Loans.

2. Previous Credit Rejection
   - Borrowers with at least one previously refused
     application exhibited a higher default rate (10.32%)
     compared to borrowers without previous refusals (7.07%).
   - Borrowers without previous applications had the
     lowest default rate (5.96%).

3. Requested VS. Granted Credit
   - Approximately 39% of previous applications received
     the full requested amount, another 39% received
     a higher amount, and 21% received less.
   - At borrower level, those who received more credit
     than requested exhibited a higher default rate (8.83%),
     compared to those who received less (6.71%).

4. Down Payment Behavior
   - Borrowers with no down payment information exhibited
     the highest default rate (9.26%).
   - Borrowers with higher average down payment rates
     showed considerably lower default risk (5.95%).
   - This relationship remained consistent across different
     credit amount and income groups, suggesting that
     down payment behavior provides additional insight
     into borrower credit risk.
*/


SELECT "NAME_CONTRACT_TYPE", COUNT(*), ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS share
FROM previous_application
GROUP BY 1;

/* The share of contracts mainly distributed among Cash Loans (45%) 
and Consumer Loans (44%), followed by Revolving Loans (12%). */



SELECT "NAME_CONTRACT_STATUS", COUNT(*), ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS share
FROM previous_application
GROUP BY 1;
		
/* The majority of previous loan applications (62.07%) were approved,
indicating that most applicants successfully obtained financing. 
Approximately 18.94% of applications were canceled before completion,
while 17.40% were refused by the lender. Only 1.58% of approved offers
were ultimately left unused, suggesting that borrowers generally
accepted financing once it was approved. */



WITH refused AS(
SELECT  "SK_ID_CURR",
	MAX(CASE
			WHEN "NAME_CONTRACT_STATUS" = 'Refused' THEN 1
			ELSE 0 
		END ) AS ever_refused
FROM previous_application
GROUP BY "SK_ID_CURR"
)
SELECT 
	CASE
		WHEN b.ever_refused = 1 THEN 'Had Refused Application'
		WHEN b.ever_refused = 0 THEN 'No Refused Application'
		ELSE 'No Previous Application'
	END AS refused_status,
	COUNT(*) AS borrowers,
	COUNT(*) FILTER(WHERE a."TARGET" = 1) AS defaults,
	ROUND(100.0 * COUNT(*) FILTER(WHERE a."TARGET" = 1) / COUNT(*), 2) AS default_rate
FROM application_train_staging a
	LEFT JOIN refused b
		ON a."SK_ID_CURR" = b."SK_ID_CURR"
GROUP BY 1;

/* Previous application outcomes show a meaningful relationship with default risk.
Borrowers with at least one previously refused application exhibit a 
higher default rate (10.32%) compared with borrowers whose previous applications
were never refused (7.07%). This suggests that previous credit rejection history
may capture underlying financial risk, potentially reflecting unsuccessful 
credit applications, insufficient creditworthiness, or increased credit-seeking behavior.
Borrowers without previous applications show the lowest default rate (5.96%),
although this group represents a smaller portion of the dataset. */



SELECT
	CASE
		WHEN "AMT_APPLICATION" = "AMT_CREDIT" THEN 'Full Amount'
		WHEN "AMT_APPLICATION" < "AMT_CREDIT" THEN 'Higher than Application'
		WHEN "AMT_APPLICATION" IS NULL OR "AMT_CREDIT" IS NULL THEN 'Missing'
		ELSE 'Less than Application'
	END AS amount,
	COUNT(*) applications,
	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS share
FROM previous_application
GROUP BY 1;

/* Previous application analysis shows that 39% of applications 
received the full requested amount, while another 39% received
a higher amount than initially requested. Only 21% of applications
were approved for a lower amount than requested. */



WITH loan AS(
	SELECT
		"SK_ID_CURR",
		MAX(
			CASE
				WHEN "AMT_APPLICATION" > "AMT_CREDIT" THEN 1
				ELSE 0
		  END) AS ever_had_less
	FROM previous_application
	GROUP BY "SK_ID_CURR"
)
SELECT 
		CASE
			WHEN b.ever_had_less = 1 THEN 'Granted Less than Requested'
			ELSE 'Granted Equal or More than Requested'
		END AS status,
		COUNT(*) AS borrowers,
		COUNT(*) FILTER(WHERE a."TARGET" = 1) AS defaults,
		ROUND(100.0 * COUNT(*) FILTER(WHERE a."TARGET" = 1) / COUNT(*), 2) AS default_rate
FROM application_train_staging a
	LEFT JOIN loan b
		ON a."SK_ID_CURR" = b."SK_ID_CURR"
GROUP BY 1;

/* Receiving a lower approved amount than the requested amount
does not appear to be associated with higher default risk. 
In fact, borrowers who previously received less than their requested 
amount show a lower default rate (7.29%) compared with those who
received the same or a higher amount (9.20%). This suggests that 
reduced credit approval alone may not be a strong indicator of future repayment difficulties. */



WITH amount AS(
	SELECT
		"SK_ID_CURR",
		SUM("AMT_APPLICATION") AS total_application,
		SUM("AMT_CREDIT") AS total_credit
	FROM previous_application
	GROUP BY "SK_ID_CURR"
),
ratio AS(
	SELECT *,
		total_credit / NULLIF(total_application, 0) AS client_ratio
	FROM amount
)
SELECT
    CASE
        WHEN client_ratio < 1 THEN 'Lower than Requested'
        WHEN client_ratio = 1 THEN 'Exact Amount'
        WHEN client_ratio > 1 THEN 'Higher than Requested'
		ELSE 'No Previous Application'
    END AS approval_ratio_group,
	COUNT(*) AS borrowers,
	COUNT(*) FILTER(WHERE a."TARGET" = 1) AS defaults,
	ROUND(100.0 * COUNT(*) FILTER(WHERE a."TARGET" = 1) / COUNT(*), 2) AS default_rate
FROM application_train_staging a
	LEFT JOIN ratio b
		ON a."SK_ID_CURR" = b."SK_ID_CURR"
GROUP BY 1
ORDER BY 1;

/* Approval behavior shows a moderate relationship with default risk.
Borrowers who previously received more credit than requested exhibit
the highest default rate (8.83%), while those who received less than 
requested show the lowest default rate among borrowers with previous 
applications (6.71%). This suggests that higher credit approval relative
to requested amounts may be associated with increased risk, potentially
due to greater credit exposure. */



SELECT 
CASE
    WHEN "RATE_DOWN_PAYMENT" IS NULL THEN 'No Down Payment Information'
    WHEN "RATE_DOWN_PAYMENT" <= 0 THEN 'No Down Payment'
    WHEN "RATE_DOWN_PAYMENT" <= 0.10 THEN 'Low Down Payment'
    WHEN "RATE_DOWN_PAYMENT" <= 0.30 THEN 'Medium Down Payment'
    WHEN "RATE_DOWN_PAYMENT" > 0.30 THEN 'High Down Payment'
END AS groups,
COUNT(*),
ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2)
FROM previous_application
GROUP BY 1;

/* The majority of previous applications either had no down payment (22.14%)
or a medium down payment (17.59%). Low and high down payment applications
represented smaller shares, accounting for 4.38% and 2.26% respectively. */



WITH down_avg AS(
	SELECT
		"SK_ID_CURR",
		AVG("RATE_DOWN_PAYMENT") AS avg_down_payment
	FROM previous_application
	GROUP BY "SK_ID_CURR"
)
SELECT
	CASE
		WHEN avg_down_payment IS NULL THEN '1. No Down Payment Information'
    	WHEN avg_down_payment <= 0 THEN '2. No Down Payment'
    	WHEN avg_down_payment <= 0.10 THEN '3. Low Down Payment'
    	WHEN avg_down_payment <= 0.30 THEN '4. Medium Down Payment'
    	WHEN avg_down_payment > 0.30 THEN '5. High Down Payment'
	END AS payment_status,
	COUNT(*) AS borrowers,
	COUNT(*) FILTER(WHERE a."TARGET" = 1) AS defaults,
	ROUND(100.0 * COUNT(*) FILTER(WHERE a."TARGET" = 1) / COUNT(*), 2) AS default_rate
FROM application_train a
	LEFT JOIN down_avg b
		ON a."SK_ID_CURR" = b."SK_ID_CURR"
GROUP BY 1
ORDER BY 1;

/* Down payment behavior shows a clear relationship with default risk.
Borrowers with no down payment history exhibit the highest default rate (9.26%),
while borrowers with higher average down payment rates show considerably 
lower default risk (5.95%). This suggests that a larger upfront financial
contribution may indicate stronger repayment capacity or lower reliance on external financing. */



WITH borrower_features AS (
	SELECT
		"SK_ID_CURR",
		AVG("AMT_CREDIT") AS avg_credit,
		AVG("RATE_DOWN_PAYMENT") AS avg_down_payment
	FROM previous_application
	GROUP BY "SK_ID_CURR"
),
credit_groups AS (
	SELECT *,
		CASE
			WHEN avg_credit IS NULL THEN '6. No Previous Application'
			WHEN NTILE(5) OVER(ORDER BY avg_credit) = 1 THEN '1. Lowest Credit 20%'
			WHEN NTILE(5) OVER(ORDER BY avg_credit) = 2 THEN '2. Lower-Middle Credit 20%'
			WHEN NTILE(5) OVER(ORDER BY avg_credit) = 3 THEN '3. Middle Credit 20%'
			WHEN NTILE(5) OVER(ORDER BY avg_credit) = 4 THEN '4. Upper-Middle Credit 20%'
			WHEN NTILE(5) OVER(ORDER BY avg_credit) = 5 THEN '5. Highest Credit 20%'
		END AS credit_bucket,
		CASE
			WHEN avg_down_payment IS NULL THEN 'No Information'
			WHEN avg_down_payment <= 0 THEN 'No Down Payment'
			WHEN avg_down_payment <= 0.10 THEN 'Low Down Payment'
			WHEN avg_down_payment <= 0.30 THEN 'Medium Down Payment'
			ELSE 'High Down Payment'
		END AS down_payment_bucket
	FROM borrower_features
),
default_rates AS (
	SELECT
		credit_bucket,
		down_payment_bucket,
		COUNT(*) AS borrowers,
		ROUND(100.0 * COUNT(*) FILTER(WHERE a."TARGET" = 1) / COUNT(*), 2) AS default_rate
	FROM application_train_staging a
	LEFT JOIN credit_groups b
		ON a."SK_ID_CURR" = b."SK_ID_CURR"
	GROUP BY 1,2
)
SELECT
	credit_bucket,
	MAX(CASE WHEN down_payment_bucket = 'No Information' 
		THEN default_rate END) AS no_information,
	MAX(CASE WHEN down_payment_bucket = 'No Down Payment' 
		THEN default_rate END) AS no_down_payment,
	MAX(CASE WHEN down_payment_bucket = 'Low Down Payment' 
		THEN default_rate END) AS low_down_payment,
	MAX(CASE WHEN down_payment_bucket = 'Medium Down Payment' 
		THEN default_rate END) AS medium_down_payment,
	MAX(CASE WHEN down_payment_bucket = 'High Down Payment' 
		THEN default_rate END) AS high_down_payment
FROM default_rates
GROUP BY credit_bucket
ORDER BY credit_bucket;

/* Down payment behavior remains a meaningful indicator of default risk
even after accounting for credit amount. Across all credit size groups,
borrowers with higher average down payments consistently exhibit lower 
default rates, while borrowers with no down payment show higher risk.
This suggests that the relationship between down payment and default risk
is not solely driven by loan size, but may also reflect differences 
in borrower financial capacity and commitment. */



WITH borrower_features AS(
	SELECT
		p."SK_ID_CURR",
		AVG(p."RATE_DOWN_PAYMENT") AS avg_down_payment,
		a."AMT_INCOME_TOTAL" AS income
	FROM previous_application p
	LEFT JOIN application_train_staging a
		ON p."SK_ID_CURR" = a."SK_ID_CURR"
	GROUP BY p."SK_ID_CURR", a."AMT_INCOME_TOTAL"
),
income_groups AS(
	SELECT *,
		CASE
			WHEN income IS NULL THEN '6. No Income Information'
			WHEN NTILE(5) OVER(ORDER BY income) = 1 THEN '1. Lowest Income 20%'
			WHEN NTILE(5) OVER(ORDER BY income) = 2 THEN '2. Lower-Middle Income 20%'
			WHEN NTILE(5) OVER(ORDER BY income) = 3 THEN '3. Middle Income 20%'
			WHEN NTILE(5) OVER(ORDER BY income) = 4 THEN '4. Upper-Middle Income 20%'
			WHEN NTILE(5) OVER(ORDER BY income) = 5 THEN '5. Highest Income 20%'
		END AS income_bucket,
		CASE
			WHEN avg_down_payment IS NULL THEN 'No Information'
			WHEN avg_down_payment <= 0 THEN 'No Down Payment'
			WHEN avg_down_payment <= 0.10 THEN 'Low Down Payment'
			WHEN avg_down_payment <= 0.30 THEN 'Medium Down Payment'
			ELSE 'High Down Payment'
		END AS down_payment_bucket
	FROM borrower_features
),
default_rates AS(
	SELECT
		b.income_bucket,
		b.down_payment_bucket,
		COUNT(*) AS borrowers,
		ROUND(100.0 * COUNT(*) FILTER(WHERE a."TARGET" = 1) / COUNT(*), 2) AS default_rate
	FROM application_train_staging a
	LEFT JOIN income_groups b
		ON a."SK_ID_CURR" = b."SK_ID_CURR"
	GROUP BY b.income_bucket, b.down_payment_bucket
)
SELECT
	income_bucket,
	MAX(CASE WHEN down_payment_bucket = 'No Information'
		THEN default_rate END) AS no_information,
	MAX(CASE WHEN down_payment_bucket = 'No Down Payment'
		THEN default_rate END) AS no_down_payment,
	MAX(CASE WHEN down_payment_bucket = 'Low Down Payment'
		THEN default_rate END) AS low_down_payment,
	MAX(CASE WHEN down_payment_bucket = 'Medium Down Payment'
		THEN default_rate END) AS medium_down_payment,
	MAX(CASE WHEN down_payment_bucket = 'High Down Payment'
		THEN default_rate END) AS high_down_payment
FROM default_rates
GROUP BY income_bucket
ORDER BY income_bucket;

/* Down payment behavior remains a significant differentiator of default 
risk after controlling for income levels. Across all income groups, 
borrowers with higher average down payments consistently demonstrate 
lower default rates, while borrowers with no down payment show higher risk. 
Although income remains an important predictor of repayment ability, where
higher-income borrowers show lower default rates regardless of down payment behavior,
down payment behavior provides additional insight into borrower financial capacity and credit risk. */
