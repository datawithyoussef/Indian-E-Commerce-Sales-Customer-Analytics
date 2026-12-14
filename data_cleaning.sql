/* =====================================================================
   Indian E-Commerce: Data Audit & Cleaning (SQL Server / T-SQL)
   ===================================================================== */
USE IndianEcommerceDB;


GO
/* ---------- 1. Data exploration ---------- */
SELECT TOP 10 *
FROM   customers;

-- All columns and data types
SELECT   TABLE_SCHEMA,
         TABLE_NAME,
         COLUMN_NAME,
         DATA_TYPE,
         CHARACTER_MAXIMUM_LENGTH,
         NUMERIC_PRECISION,
         NUMERIC_SCALE
FROM     INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Time frame of the data
SELECT MIN(Order_Date) AS First_Order,
       MAX(Order_Date) AS Last_Order
FROM   sales;

/* ---------- 2. Integrity checks ---------- */
-- Row counts and primary key uniqueness
SELECT 'customers' AS TableName,
       COUNT(*) AS TotalRows,
       COUNT(DISTINCT Customer_ID) AS UniqueIDs
FROM   customers
UNION ALL
SELECT 'products',
       COUNT(*),
       COUNT(DISTINCT Product_ID)
FROM   products
UNION ALL
SELECT 'sales',
       COUNT(*),
       COUNT(DISTINCT Order_ID)
FROM   sales;

-- Repeated Order_ID + Product_ID in sales
SELECT   Order_ID,
         Product_ID,
         COUNT(*) AS Cnt
FROM     sales
GROUP BY Order_ID, Product_ID
HAVING   COUNT(*) > 1;

-- Sales pointing to missing customers or products
SELECT SUM(CASE WHEN c.Customer_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Customers,
       SUM(CASE WHEN p.Product_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Products
FROM   sales AS s
       LEFT OUTER JOIN
       customers AS c
       ON s.Customer_ID = c.Customer_ID
       LEFT OUTER JOIN
       products AS p
       ON s.Product_ID = p.Product_ID;

/* ---------- 3. Null values and logical errors (raw data) ---------- */
SELECT SUM(CASE WHEN Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Null_Delivery,
       SUM(CASE WHEN Coupon_Code IS NULL THEN 1 ELSE 0 END) AS Null_Coupon,
       SUM(CASE WHEN Rating IS NULL THEN 1 ELSE 0 END) AS Null_Rating,
       SUM(CASE WHEN Delivery_Date < Order_Date THEN 1 ELSE 0 END) AS Invalid_Dates,
       SUM(CASE WHEN Quantity <= 0
                     OR Total_Amount < 0 THEN 1 ELSE 0 END) AS Invalid_Amounts,
       SUM(CASE WHEN ROUND(Order_Value + Shipping_Cost - ISNULL(Coupon_Discount, 0), 2) <> ROUND(Total_Amount, 2) THEN 1 ELSE 0 END) AS Math_Mismatch
FROM   sales;

-- Inspect the mismatched rows
SELECT TOP 20 Order_ID,
              Order_Value,
              Shipping_Cost,
              Coupon_Discount,
              Total_Amount,
              ROUND(Order_Value + Shipping_Cost - ISNULL(Coupon_Discount, 0), 2) AS Expected_Total,
              ROUND(Total_Amount - (Order_Value + Shipping_Cost - ISNULL(Coupon_Discount, 0)), 2) AS Difference
FROM   sales
WHERE  ROUND(Order_Value + Shipping_Cost - ISNULL(Coupon_Discount, 0), 2) <> ROUND(Total_Amount, 2);

-- Category distributions
SELECT   Order_Status,
         COUNT(*) AS Cnt
FROM     sales
GROUP BY Order_Status;

SELECT   Payment_Mode,
         COUNT(*) AS Cnt
FROM     sales
GROUP BY Payment_Mode;

SELECT   Category,
         COUNT(*) AS Cnt
FROM     products
GROUP BY Category;

/* ---------- 4. Cleaning ---------- */
-- Standardize empty coupons
UPDATE sales
SET    Coupon_Code     = ISNULL(NULLIF (TRIM(Coupon_Code), ''), 'No Coupon'),
       Coupon_Discount = ISNULL(Coupon_Discount, 0);

-- Convert money columns from FLOAT to DECIMAL to avoid rounding issues
ALTER TABLE sales ALTER COLUMN Unit_Price DECIMAL (12, 2);

ALTER TABLE sales ALTER COLUMN Order_Value DECIMAL (12, 2);

ALTER TABLE sales ALTER COLUMN Shipping_Cost DECIMAL (12, 2);

ALTER TABLE sales ALTER COLUMN Coupon_Discount DECIMAL (12, 2);

ALTER TABLE sales ALTER COLUMN Total_Amount DECIMAL (12, 2);

ALTER TABLE products ALTER COLUMN Original_Price DECIMAL (12, 2);

ALTER TABLE products ALTER COLUMN Discount_Amount DECIMAL (12, 2);

ALTER TABLE products ALTER COLUMN Selling_Price DECIMAL (12, 2);

ALTER TABLE customers ALTER COLUMN Total_Spent DECIMAL (14, 2);


GO
-- Recalculate Total_Amount; floor at 0 when the coupon exceeds order value + shipping
UPDATE sales
SET    Total_Amount = CASE WHEN Order_Value + Shipping_Cost - Coupon_Discount < 0 THEN 0 ELSE Order_Value + Shipping_Cost - Coupon_Discount END;


GO
/* ---------- 5. Post-cleaning verification (all should be 0) ---------- */
SELECT SUM(CASE WHEN Coupon_Code IS NULL THEN 1 ELSE 0 END) AS Remaining_Null_Coupons,
       SUM(CASE WHEN Total_Amount < 0 THEN 1 ELSE 0 END) AS Negative_Totals,
       SUM(CASE WHEN Total_Amount <> CASE WHEN Order_Value + Shipping_Cost - Coupon_Discount < 0 THEN 0 ELSE Order_Value + Shipping_Cost - Coupon_Discount END THEN 1 ELSE 0 END) AS Remaining_Math_Mismatch
FROM   sales;


GO
/* ---------- 6. Views used by Power BI ---------- */
-- 1. Fact Table: Sales
CREATE OR ALTER VIEW dbo.vw_Fact_Sales
AS
SELECT Order_ID,
       Customer_ID,
       Product_ID,
       Order_Date,
       Order_Time,
       Delivery_Date,
       DATEDIFF(DAY, Order_Date, Delivery_Date) AS Delivery_Days,
       Quantity,
       Unit_Price,
       Order_Value,
       Shipping_Cost,
       Coupon_Code,
       Coupon_Discount,
       Total_Amount,
       Payment_Mode,
       Order_Status,
       Rating
FROM   dbo.sales;


GO
-- 2. Dimension Table: Customers
CREATE OR ALTER VIEW dbo.vw_Dim_Customers
AS
SELECT Customer_ID,
       Customer_Name,
       Gender,
       Age,
       Age_Group,
       Date_of_Birth,
       City,
       State,
       Pincode,
       Registration_Date,
       Customer_Tier,
       Total_Orders,
       Total_Spent
FROM   dbo.customers;


GO
-- 3. Dimension Table: Products
CREATE OR ALTER VIEW dbo.vw_Dim_Products
AS
SELECT Product_ID,
       Product_Name,
       Category,
       Brand,
       Original_Price,
       Discount_Percent,
       Discount_Amount,
       Selling_Price,
       Stock_Quantity,
       Weight_kg,
       Avg_Rating,
       Total_Reviews
FROM   dbo.products;
