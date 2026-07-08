-- Creating a new table - 
CREATE DATABASE Superstore_Practice;
GO

USE Superstore_Practice;
GO

-- DROPING DATABASE
USE master;
GO

ALTER DATABASE Superstor_Practice
SET SINGLE_USER
WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE Superstor_Practice
GO

SELECT *
FROM superstore_data;

-- Create Schema 
CREATE SCHEMA sales;
GO

CREATE TABLE sales.Customers
(
Row_ID INT,
Customer_ID VARCHAR(50),
Customer_Name VARCHAR(50),
Region VARCHAR(50),
Segment VARCHAR(50)
CONSTRAINT PK_customers PRIMARY KEY(Row_ID)
)
GO;

-- inserting a DATA

INSERT INTO sales.Customers
(
Row_ID,
Customer_ID,
Customer_Name,
Region,
Segment
)
SELECT DISTINCT
Row_ID,
Customer_ID,
Customer_Name,
Region,
Segment
FROM sales.Orders





-- Q1.How many total orders are in the dataset?
select
COUNT(Order_ID) AS Total_orders
FROM sales.orders;

-- Q2.What is the total sales amount?
SELECT
SUM(Sales) AS Total_Sales
FROM sales.orders;

-- Q3.Which 10 products generated the highest sales?
SELECT TOP 10
Product_Name,
SUM(Sales) AS Total_Sales
FROM sales.orders
GROUP BY Product_Name
ORDER BY SUM(Sales) DESC;

-- Q4.How many unique customers does the company have?
SELECT
DISTINCT Customer_ID,
COUNT(Customer_Name) AS Unique_Customers
FROM sales.orders
GROUP BY Customer_ID;

-- Q5.Which states generated the highest sales?
SELECT TOP 10 
State AS States,
SUM(Sales) Total_Sales
FROM sales.orders
GROUP BY State
ORDER BY SUM(Sales) DESC;

-- Q6.Which regions have the highest and lowest sales?
WITH CTE_regions AS (
SELECT
Region,
SUM(Sales) AS Total_Sales
FROM sales.orders
GROUP BY Region
) 
, region_highest_sales AS (
SELECT  TOP 1
Region,
Total_Sales
FROM CTE_regions
ORDER BY Total_Sales DESC
), region_lowest_sales AS (
SELECT TOP 1
Region,
Total_Sales
FROM CTE_regions
ORDER BY Total_Sales ASC
)
SELECT
H.Region,
H.Total_Sales AS Highest_Sales,
L.Region,
L.Total_Sales AS Lowest_Sales
FROM region_highest_sales H
CROSS JOIN region_lowest_sales L


-- Q7.Which category generated the highest sales?
SELECT
category,
SUM(Sales) AS Highest_Sales
FROM sales.orders
GROUP BY category
ORDER BY Highest_Sales DESC

-- Q8.Show the total sales for every sub-category.

SELECT 
Sub_Category,
SUM(Sales) AS Total_Sales
FROM sales.orders
GROUP BY Sub_Category
ORDER BY Total_Sales

-- Q9.Which customers spent the most money?
SELECT 
customer_name,
SUM(Sales) AS Total_Sales
FROM sales.orders
GROUP BY Customer_Name
ORDER BY Total_Sales DESC

-- Q10.Which shipping mode is used the most?
SELECT TOP 1
Ship_Mode,
COUNT(*) AS Total_Orders
FROM sales.orders
GROUP BY Ship_Mode
ORDER BY Total_Orders DESC 

-- Q11.Show total sales by year.
SELECT 
YEAR(Order_Date) AS yearly_orders,
SUM(Sales) AS total_sales
FROM sales.orders
GROUP BY YEAR(Order_Date)
ORDER BY total_sales

-- Q12.Show total sales by month.
SELECT
DATENAME(MONTH,Order_Date) AS Monthly_orders,
SUM(Sales) Total_Sales
FROM sales.orders
GROUP BY DATENAME(MONTH,Order_Date),
MONTH(Order_Date)
ORDER BY MONTH(Order_Date)

/* Q13.JOIN & Window Functions
Imagine your manager asks:
"Who are our Top 10 customers?"
Return:
•	Customer Name 
•	Total Sales 
•	Customer Rank 
Use a window function. */
USE Superstore_Practice

WITH CustomerSales AS
(
SELECT 
c.Customer_Name,
SUM(o.Sales) AS Total_Sales
FROM sales.Customers c
LEFT JOIN sales.Orders o
ON c.Row_ID = o.Row_ID
GROUP BY c.Customer_Name
)
SELECT TOP 10
customer_name,
Total_sales,
RANK() OVER(ORDER BY Total_Sales DESC) AS Customer_Rank
FROM CustomerSales
ORDER BY Customer_Rank

/*
Q14.Rank every product inside its category from highest sales to lowest.
Expected output:
Category	Product	Sales	Rank
*/
SELECT
Category,
Product_Name,
SUM(sales) Product_Sales,
rank() OVER(PARTITION BY Category ORDER BY SUM(sales) DESC) AS product_rank
FROM sales.Orders
GROUP BY Category,
Product_Name;

/*
Q15.Find customers whose total purchases are above the average customer spending.
This requires:
•	GROUP BY 
•	Subquery 
•	AVG() 
*/

SELECT 
customer_id,
SUM(Sales) AS TotalSpent
FROM sales.orders
GROUP BY customer_id
HAVING SUM(Sales) >
(
SELECT AVG(total_sales)
FROM
(
SELECT
Customer_ID,
SUM(Sales) AS total_sales
FROM sales.Orders
GROUP BY Customer_ID
) AS total_average
)
ORDER BY TotalSpent DESC