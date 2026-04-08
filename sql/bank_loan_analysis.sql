SELECT * FROM bank_loan_data

--total loan applications
SELECT COUNT(id) AS Total_Loan_Applications FROM bank_loan_data

--MTD loan applications
SELECT COUNT(id) AS MTD_Total_Applications FROM bank_loan_data
WHERE
MONTH(issue_date) = (SELECT MAX(MONTH(issue_date)) FROM bank_loan_data) AND 
YEAR(issue_date) = (SELECT MAX(YEAR(issue_date)) FROM bank_loan_data)

--previous month loan applications
SELECT COUNT(id) AS PMTD_Total_Applications FROM bank_loan_data
WHERE 
MONTH(issue_date) = (SELECT MAX(MONTH(issue_date)-1) FROM bank_loan_data) AND 
YEAR(issue_date) = (SELECT MAX(YEAR(issue_date)) FROM bank_loan_data)

--Month-on-Month Loan Application = (MTD-PMTD)/PMTD
WITH MTD AS (
    SELECT COUNT(id) AS MTD_Total
    FROM bank_loan_data
    WHERE 
    YEAR(issue_date) = YEAR((SELECT MAX(issue_date) FROM bank_loan_data))
    AND MONTH(issue_date) = MONTH((SELECT MAX(issue_date) FROM bank_loan_data))
),
PMTD AS (
    SELECT COUNT(id) AS PMTD_Total
    FROM bank_loan_data
    WHERE 
    YEAR(issue_date) = YEAR(DATEADD(MONTH, -1, (SELECT MAX(issue_date) FROM bank_loan_data)))
    AND MONTH(issue_date) = MONTH(DATEADD(MONTH, -1, (SELECT MAX(issue_date) FROM bank_loan_data)))
)
SELECT 
    MTD_Total,
    PMTD_Total,
    (MTD_Total - PMTD_Total)*100 / PMTD_Total AS MoM_Percentage
FROM MTD, PMTD;

--Total Funded Amount
SELECT CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount 
FROM bank_loan_data

--Total Recieved Amount
SELECT CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount 
FROM bank_loan_data

--MTD Total Recieved Amount
SELECT CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS MTD_Total_Recieved_Amount 
FROM bank_loan_data
WHERE MONTH(issue_date) = 12 AND YEAR(issue_date) = 2021

--Average Interest Rate
SELECT CAST(AVG(int_rate)*100 AS DECIMAL(5,2)) AS Average_Rate_Interest 
FROM bank_loan_data	

--MTD Average Interest Rate
SELECT CAST(AVG(int_rate)*100 AS DECIMAL(5,2)) AS MTD_Average_Rate_Interest 
FROM bank_loan_data	
WHERE
MONTH(issue_date) = (SELECT MAX(MONTH(issue_date)) FROM bank_loan_data) AND 
YEAR(issue_date) = (SELECT MAX(YEAR(issue_date)) FROM bank_loan_data)

--Average Debt-to-Income Ratio
SELECT CAST(AVG(dti)*100 AS DECIMAL(5,2)) AS Average_DTI 
FROM bank_loan_data	

--GOOD Loan vs BAD Loan Metrics

--GOOD Loan Applications Percentage
SELECT
    (COUNT(CASE WHEN loan_status IN ('Fully Paid' , 'Current') THEN id END)*100)/
    COUNT(id) AS Good_Loan_Application_Percentage 
FROM bank_loan_data

--Good Loan Applications
SELECT 
(COUNT(id))
AS Good_Loan_Application 
FROM bank_loan_data
WHERE loan_status = 'Fully Paid' OR loan_status = 'Current'

--Good Loan Funded Amount
SELECT CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Good_Funded_Amount FROM bank_loan_data
WHERE loan_status = 'Fully Paid' OR loan_status = 'Current'

--Good Loan Recieved Amount
SELECT CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Good_Recieved_Amount FROM bank_loan_data
WHERE loan_status = 'Fully Paid' OR loan_status = 'Current'

--BAD Loan Applications Percentage
SELECT 
    (COUNT(CASE WHEN loan_status = 'Charged Off' THEN id END)*100)/
    COUNT(id) AS Bad_Loan_Application_Percentage
FROM bank_loan_data

--BAD Loan Applications 
SELECT 
COUNT(id)
AS Bad_Loan_Application
FROM bank_loan_data
WHERE loan_status = 'Charged Off'

--Bad Loan Funded Amount
SELECT CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Bad_Funded_Amount FROM bank_loan_data
WHERE loan_status = 'Charged Off'

--Bad Loan Recieved Amount
SELECT CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Bad_Recieved_Amount FROM bank_loan_data
WHERE loan_status = 'Charged Off'

--Comparing all Metrics with Loan Status
SELECT
    (CASE WHEN loan_status IN ('Fully Paid' , 'Current') 
    THEN 'Good Loan : '+loan_status 
    ELSE 'Bad Loan : '+loan_status END) AS Loan_Classification,
    COUNT(id) AS Total_Applications,
    CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount,
    CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount,
    ROUND(AVG(int_rate)*100, 2) AS Average_Rate_of_Interest,
    ROUND(AVG(dti)*100 , 2) AS Average_DTI
FROM bank_loan_data
GROUP BY(loan_status)

--monthly trend by issue date 
SELECT 
    MONTH(issue_date) AS Month_Number,
    DATENAME(MONTH, issue_date) AS Months,
    COUNT(id) AS Total_Applications,
    CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount,
    CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount
FROM bank_loan_data
GROUP BY MONTH(issue_date), DATENAME(MONTH, issue_date)
ORDER BY MONTH(issue_date)

--regional analysis by state
SELECT
    address_state,
     COUNT(id) AS Total_Applications,
    CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount,
    CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount
FROM bank_loan_data
GROUP BY address_state
ORDER BY Total_Applications DESC

--employee length analysis
SELECT
    emp_length,
    COUNT(id) AS Total_Applications,
    CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount,
    CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount
FROM bank_loan_data
GROUP BY emp_length
ORDER BY emp_length

--purpose analysis
SELECT
    purpose,
    COUNT(id) AS Total_Applications,
    CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount,
    CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount
FROM bank_loan_data
GROUP BY purpose
ORDER BY Total_Applications

--home ownership analysis
SELECT
    home_ownership,
    COUNT(id) AS Total_Applications,
    CONCAT(CAST(SUM(loan_amount)/1000000 AS DECIMAL(10,2)),' M') AS Total_Funded_Amount,
    CONCAT(CAST(SUM(total_payment)/1000000 AS DECIMAL(10,2)),' M') AS Total_Recieved_Amount
FROM bank_loan_data
GROUP BY home_ownership
ORDER BY Total_Applications DESC