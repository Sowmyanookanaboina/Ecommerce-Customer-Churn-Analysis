CREATE database ecommerce;

USE ecommerce;

SHOW databases;


Show Tables;



-- ===============Data Validation=========================

-- Verify Total Records imported
 
Select Count(*) From ecommerce_churn;

-- Lets describe the table to check column names as well as data types
describe ecommerce_churn;

-- to display columns
SHOW COLUMNS FROM ecommerce_churn;

-- change column name ï»¿CustomerID to CustomerID
Alter Table ecommerce_churn
Rename COLUMN ï»¿CustomerID to CustomerID;

-- ===========Data Cleaning=============================
-- Count the number of null values in data
-- As all columns are in the text data type we do this kind of calculation
SELECT
SUM(CASE WHEN Tenure = '' THEN 1 ELSE 0 END) AS Tenure_nulls,
SUM(CASE WHEN WarehouseToHome = '' THEN 1 ELSE 0 END) AS WarehouseToHome_nulls,
SUM(CASE WHEN HourSpendOnApp = '' THEN 1 ELSE 0 END) AS HourSpendOnApp_nulls,
SUM(CASE WHEN OrderAmountHikeFromlastYear = '' THEN 1 ELSE 0 END) AS OrderAmountHikeFromlastYear_nulls,
SUM(CASE WHEN CouponUsed = '' THEN 1 ELSE 0 END) AS CouponUsed_nulls,
SUM(CASE WHEN OrderCount = '' THEN 1 ELSE 0 END) AS OrderCount_nulls,
SUM(CASE WHEN DaySinceLastOrder = '' THEN 1 ELSE 0 END) AS DaySinceLastOrder_nulls
FROM ecommerce_churn;

-- SET SQL_SAFE_UPDATES = 0;
-- Conert empty strings into NULL so that we can convert text to int data type
UPDATE ecommerce_churn
SET Tenure = NULL
WHERE Tenure = '';

UPDATE ecommerce_churn
SET WarehouseToHome = NULL
WHERE WarehouseToHome = '';

UPDATE ecommerce_churn
SET HourSpendOnApp = NULL
WHERE HourSpendOnApp = '';

UPDATE ecommerce_churn
SET OrderAmountHikeFromlastYear = NULL
WHERE OrderAmountHikeFromlastYear = '';

UPDATE ecommerce_churn
SET CouponUsed = NULL
WHERE CouponUsed = '';

UPDATE ecommerce_churn
SET OrderCount = NULL
WHERE OrderCount = '';

UPDATE ecommerce_churn
SET DaySinceLastOrder = NULL
WHERE DaySinceLastOrder = '';

-- Data type Conversion
ALTER TABLE  ecommerce_churn
MODIFY COLUMN Tenure INT;

ALTER TABLE ecommerce_churn
MODIFY COLUMN WarehouseToHome INT;

ALTER TABLE ecommerce_churn
MODIFY COLUMN HourSpendOnApp INT;

ALTER TABLE ecommerce_churn
MODIFY COLUMN OrderAmountHikeFromlastYear INT;

ALTER TABLE ecommerce_churn
MODIFY COLUMN OrderCount INT;

ALTER TABLE ecommerce_churn
MODIFY COLUMN CouponUsed INT;

ALTER TABLE ecommerce_churn
MODIFY COLUMN DaySinceLastOrder INT;

-- =============NULL VALUE COUNT===================

SELECT 'Tenure' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE Tenure IS NULL 
UNION
SELECT 'WarehouseToHome' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE WarehouseToHome IS NULL 
UNION
SELECT 'HourSpendonApp' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE HourSpendonApp IS NULL 
UNION
SELECT 'OrderAmountHikeFromLastYear' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE OrderAmountHikeFromLastYear IS NULL 
UNION
SELECT 'CouponUsed' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE CouponUsed IS NULL 
UNION
SELECT 'OrderCount' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE OrderCount IS NULL 
UNION
SELECT 'DaySinceLastOrder' AS ColumnName,COUNT(*) AS NullCount FROM ecommerce_churn
WHERE DaySinceLastOrder IS NULL;




-- FIlling NULL values
-- tenure
UPDATE ecommerce_churn
SET Tenure = (SELECT avg_tenure 
			   FROM (SELECT AVG(Tenure) as avg_tenure
                      FROM ecommerce_churn
					) AS t
			 )
WHERE Tenure IS NULL;
-- WarehouseToHome
UPDATE ecommerce_churn
SET WarehouseToHome =(
                      SELECT avg_warehousetohome
                      FROM (
                            SELECT AVG(WarehouseToHome) AS avg_warehousetohome
                            FROM ecommerce_churn 
                            ) AS t
					)
WHERE WarehouseToHome IS NULL;
-- HourSpendonApp
UPDATE ecommerce_churn
SET HourSpendonApp =(
                      SELECT avg_hourspend
                      FROM (
                            SELECT ROUND(AVG(HourSpendonApp)) AS avg_hourspend
                            FROM ecommerce_churn 
                            ) AS t
					)
WHERE HourSpendonApp IS NULL;
-- OrderAmountHikeFromLastYear
UPDATE ecommerce_churn
SET OrderAmountHikeFromLastYear =(
                      SELECT avg_amounthike
                      FROM (
                            SELECT ROUND(AVG(OrderAmountHikeFromLastYear)) AS avg_amounthike
                            FROM ecommerce_churn 
                            ) AS t
					)
WHERE OrderAmountHikeFromLastYear IS NULL;
-- CouponUsed
UPDATE ecommerce_churn
SET CouponUsed =(
                      SELECT avg_coupon
                      FROM (
                            SELECT ROUND(AVG(CouponUsed)) AS avg_coupon
                            FROM ecommerce_churn 
                            ) AS t
					)
WHERE CouponUsed IS NULL;
-- OrderCount
UPDATE ecommerce_churn
SET OrderCount =(
                      SELECT avg_ordercount
                      FROM (
                            SELECT ROUND(AVG(OrderCount)) AS avg_ordercount
                            FROM ecommerce_churn 
                            ) AS t
					)
WHERE OrderCount IS NULL;
-- DaySinceLastOrder
UPDATE ecommerce_churn
SET DaySinceLastOrder =(
                      SELECT avg_daysincelastorder
                      FROM (
                            SELECT ROUND(AVG(DaySinceLastOrder)) AS avg_daysincelastorder
                            FROM ecommerce_churn 
                            ) AS t
					)
WHERE DaySinceLastOrder IS NULL;
-- ===================Feature Engineering=======================
-- creating a new colum from an already existing "Churn" column
ALTER TABLE ecommerce_churn
ADD COLUMN CustomerStatus VARCHAR(50);

UPDATE ecommerce_churn
SET CustomerStatus =
					(CASE WHEN Churn=1 THEN  "Churned"
                          WHEN Churn =0 THEN "Stayed" 
					END);
SELECT DISTINCT CustomerStatus FROM ecommerce_churn;
                    
-- Creeating a new column from an already existing "Complain" column
ALTER TABLE ecommerce_churn
ADD COLUMN ComplaintRecieved VARCHAR(10);
  
UPDATE ecommerce_churn
SET ComplaintRecieved = (
						CASE 
                        WHEN complain = 1 THEN "YES"
                        WHEN complain = 0 THEN "NO"
                        END
                        );

ALTER TABLE ecommerce_churn
RENAME COLUMN ComplaintRecieved TO ComplaintReceived;

SELECT DISTINCT ComplaintReceived FROM ecommerce_churn;

SELECT * FROM ecommerce_churn;

SELECT DISTINCT PreferredLoginDevice FROM ecommerce_churn;
SELECT DISTINCT PreferredPaymentMode FROM ecommerce_churn;
SELECT DISTINCT PreferedOrderCat FROM ecommerce_churn;
SELECT DISTINCT MaritalStatus FROM ecommerce_churn;

-- REDUCING REDUNDANCY in  PreferredLoginDevice,PreferredPaymentMode,PreferedOrderCat COLUMNs
UPDATE ecommerce_churn
SET PreferredLoginDevice = "Phone"
WHERE PreferredLoginDevice ="Mobile Phone";

UPDATE ecommerce_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode ="CC";

UPDATE ecommerce_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode ='COD';

UPDATE ecommerce_churn
SET PreferedOrderCat ='Mobile'
WHERE PreferedOrderCat ='Mobile Phone';

SELECT* FROM ecommerce_churn;
SHOW COLUMNS FROM ecommerce_churn;

-- =================EXPLORING NUMERICAL COLUMNS====================
SELECT 
MIN(Tenure) AS Min_Tenure,
MAX(Tenure) AS Max_Tenure,

MIN(CityTier) AS Min_Citytier,
MAX(CityTier) AS Max_Citytier,

MIN(WarehouseToHome) AS Min_WarehouseToHome,
MAX(WarehouseToHome) AS Max_WarehouseToHome,

MIN(HourSpendOnApp) AS Min_HourSpendOnApp,
MAX(HourSpendOnApp) AS Max_HourSpendOnApp,

MIN(NumberOfAddress) AS Min_NumberOfAddress,
MAX(NumberOfAddress) AS Max_NumberOfAddress,

MIN(OrderAMountHikeFromlastYear) AS Min_OrderAMountHikeFromlastYear,
MAX(OrderAMountHikeFromlastYear) AS Max_OrderAMountHikeFromlastYear,

MIN(CouponUsed) AS Min_CouponUsed,
MAX(CouponUsed) AS Max_CouponUsed,

MIN(OrderCount) AS Min_OrderCount,
MAX(OrderCount) AS Max_OrderCount,

MIN(CashbackAmount) AS Min_CashbackAmount,
MAX(CashbackAmount) AS Max_CashbackAmount
FROM ecommerce_churn;

SELECT DISTINCT WarehouseToHome,Count(WarehouseToHome)
FROM ecommerce_churn
GROUP BY WarehouseToHome
ORDER BY WarehouseToHome;
-- IF we can observe there are 2 values 126,127 which might be wrongly entered.so update them
UPDATE ecommerce_churn
SET WarehouseToHome = 26
WHERE WarehouseToHome =126;

UPDATE ecommerce_churn
SET WarehouseToHome =27
WHERE WarehouseToHome =127;

-- SOlving some business Questions
-- 1.What is the overall customer churn rate?
SELECT COUNT(*) AS Total_Customers,SUM(Churn) AS Total_churn,
ROUND(
		(SUM(CASE WHEN CustomerStatus ="Churned" THEN 1 ELSE 0 END)
        /Count(*)) *100.0,2) 
        AS Churn_rate
FROM ecommerce_churn;
-- Churn rate is 16.84

-- 2. How does the churn rate vary based on the preferred login device?
SELECT PreferredLoginDevice,COUNT(*) AS Total_Customers,
SUM(Churn) AS Total_churned,
ROUND(
	(SUM(CASE WHEN CustomerStatus ="Churned" Then 1 ELSE 0 END)
    /COUNT(*))*100.0,2)
    AS Churn_rate
FROM ecommerce_churn
GROUP BY PreferredLoginDevice;
-- churn rate is high in computer with 19.83 and in phone 15.62

-- 3.What is the distribution of customers across different city tiers?
SELECT CityTier,COUNT(*) AS Total_Customers,
ROUND(
	(COUNT(*)/(SELECT COUNT(*) FROM ecommerce_churn))*100.0, 2
	) AS Distribution,
SUM(Churn) AS Total_Churned,
ROUND(
	(SUM(Churn)*100.0)/Count(*),2
	)As Churn_rate
 FROM ecommerce_churn
 GROUP BY CityTier
 ORDER BY Distribution DESC;
 -- more number of customers in tier1 city but churnrate is low there as
 -- compared to city tier2 and 3
 
-- 4. Is there any correlation between the warehouse-to-home distance and customer churn?
SELECT CustomerStatus,
ROUND(AVG(WarehouseToHome),2) AS Avg_distance
FROM ecommerce_churn
GROUP BY CustomerStatus;
-- there is a relation between distance and churn rate because
-- as we observe that avg distance is higher for churned than stayed people.

-- ANOTHER VERSION
ALTER TABLE ecommerce_churn
ADD COLUMN WarehouseToHomeRange VARCHAR(50);

UPDATE ecommerce_churn
SET WarehouseToHomeRange =
CASE
	WHEN WarehouseToHome <=10 THEN "Very Close Distance"
    WHEN WarehouseToHome >10 AND WarehouseToHome <= 20 THEN "Close Distance"
    WHEN WarehouseToHome >20 AND WarehouseToHome<=30 THEN "Moderate Distance"
    WHEN WarehouseToHome>30 THEN "Far Distance"
END;

SELECT WarehouseToHomeRange, COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/count(*) * 100.0 ,2
	) AS Churn_rate
FROM ecommerce_churn
GROUP BY WarehouseToHomeRange
ORDER BY Churn_rate DESC;

-- 5. Which is the most preferred payment mode among churned customers?
SELECT PreferredPaymentMode,COUNT(*) AS Total_churned
FROM ecommerce_churn
WHERE CustomerStatus ="Churned"
GROUP BY PreferredPaymentMode;
-- among all churned customers debit card is most used mode

-- Which payment mode has the highest churn rate?
SELECT PreferredPaymentMode,COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*) * 100.0,2
) AS Churn_rate
FROM ecommerce_churn
GROUP BY PreferredPaymentMode
ORDER BY Churn_rate DESC;
-- cashon delivery has more churn rate.

-- 6. What is the typical tenure for churned customers?
SELECT ROUND(AVG(Tenure)) AS AverageTenure
FROM ecommerce_churn
WHERE CustomerStatus ="Churned";
-- average tenure to churn is 4 months typically

-- Which tenure range has the highest churn rate?
ALTER TABLE ecommerce_churn
ADD COLUMN TenureRange VARCHAR(50);

UPDATE ecommerce_churn
SET TenureRange =
CASE
	WHEN Tenure <= 6 then "6 MONTHS"
    WHEN Tenure>6 AND Tenure <=12 THEN "1 YEAR"
    WHEN Tenure>12 and Tenure <=24 THEN "2 YEARS"
    WHEN Tenure>24 THEN "more than 2 years"
    END;
    
SELECT TenureRange, COUNT(*) AS Total_customers,
SUM(Churn) AS Total_Churned,
ROUND(
	SUM(Churn) *100.0/Count(*), 2
) AS Churn_rate
FROM ecommerce_churn
GROUP BY TenureRange
ORDER BY Churn_rate DESC;
-- Churn rate is more in below 6 months

-- 7.Is there any difference in churn rate between male and female customers?
SELECT Gender,COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*) *100.0 ,2
) AS Churn_rate
FROM ecommerce_churn
GROUP BY Gender
ORDER BY Churn_rate DESC;
-- churn rate is more in males.

-- 8. How does the average time spent on the app differ for churned and non-churned customers?

SELECT CustomerStatus,ROUND(avg(HourSpendOnApp)) AS Avgtimespentonapp
FROM ecommerce_churn
GROUP BY CustomerStatus
ORDER BY Avgtimespentonapp;
-- both spent approximately same time

-- 9.Does the number of registered devices impact the likelihood of churn?

SELECT NumberOfDeviceRegistered,COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/Count(*) * 100.0,2
) AS Churn_rate
FROM ecommerce_churn
GROUP BY NumberOfDeviceRegistered
ORDER BY Churn_rate DESC;
-- More login devices then more churn rate

-- 10. Which order category is most preferred among churned customers?
SELECT * FROM ecommerce_churn;

SELECT PreferedOrderCat, COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*)*100.0,2
) AS Churn_rate
FROM ecommerce_churn
GROUP BY PreferedOrderCat
ORDER BY Churn_rate DESC;

-- 11.Is there any relationship between customer satisfaction scores and churn?

SELECT SatisfactionScore,COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*) *100.0,2
)AS Churn_rate
FROM ecommerce_churn
GROUP BY SatisfactionScore
ORDER BY Churn_rate DESC;

-- 12. Does the marital status of customers influence churn behavior?

SELECT MaritalStatus,COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*) *100.0,2
)AS Churn_rate
FROM ecommerce_churn
GROUP BY MaritalStatus
ORDER BY Churn_rate DESC;
-- churn rate is more in singles

-- 13.How many addresses do churned customers have on average?

SELECT ROUND(AVG(NumberOfAddress)) AS Aveargeaddresses
FROM ecommerce_churn
WHERE CustomerStatus ="Churned";
-- on an average 4 address are present for churned customers.alter

-- 14.Do customer complaints influence churned behavior?

SELECT ComplaintReceived,COUNT(*) AS Total_customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*) *100.0,2
)AS Churn_rate
FROM ecommerce_churn
GROUP BY ComplaintReceived
ORDER BY Churn_rate DESC;
-- yes,,complaints influence churn rate..churn rate is more for those who raised complaints

-- 15. How does the use of coupons differ between churned and non-churned customers?


SELECT CustomerStatus,AVG(CouponUsed) AS Averageusageofcoupons,
SUM(CouponUsed) AS TotalCouponsused
FROM ecommerce_churn
GROUP BY CustomerStatus;

-- 16. What is the average number of days since the last order for churned customers?

SELECT ROUND(AVG(DaySinceLastOrder)) AS Avgdaysincelastorder
FROM ecommerce_churn
WHERE CustomerStatus ="Churned";
-- on an average churned customer did not place order for about 3 days before they left.

-- 17. Is there any correlation between cashback amount and churn rate?
SELECT * FROM ecommerce_churn;
SELECT
    MIN(CashbackAmount),
    MAX(CashbackAmount),
    AVG(CashbackAmount)
FROM ecommerce_churn;

SELECT CustomerStatus,AVG(CashbackAmount) AS avgcashbackamount
FROM ecommerce_churn
GROUP BY CustomerStatus;

ALTER TABLE ecommerce_churn
ADD COLUMN Cashbackrange VARCHAR(50);

SELECT DISTINCT CashbackAmount FROM ecommerce_churn;
UPDATE ecommerce_churn
SET Cashbackrange =
CASE
	WHEN CashbackAmount<=150 THEN "Low cashback"
    WHEN CashbackAmount>150 AND CashbackAmount<=250 THEN "Moderate Cashback"
    WHEN CashbackAmount>250 AND CashbackAmount<=350 THEN "High Cashback"
    WHEN CashbackAmount>350 THEN "Very high cashback"
END;

SELECT Cashbackrange,COUNT(*) AS Total_Customers,
SUM(Churn) AS Total_churned,
ROUND(
	SUM(Churn)/COUNT(*) * 100.0,2
) AS Churn_rate
FROM ecommerce_churn
GROUP BY Cashbackrange
ORDER BY Churn_rate;

