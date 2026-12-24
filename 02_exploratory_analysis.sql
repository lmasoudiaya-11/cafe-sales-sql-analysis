/* ============================================================================
   CAFE SALES — EXPLORATORY DATA ANALYSIS (EDA)
   Manager Business Questions
   ============================================================================ */

-- 1. Overall Revenue & Order Volume:
-- What is our total revenue, total number of valid transactions, total units sold, and average order value (AOV) across the entire dataset?
SELECT SUM(`Total Spent`) AS tot_revenue ,
COUNT(`Total Spent`) AS tot_num_transc ,
SUM(Quantity) AS tot_units_sold ,
AVG(`Total Spent`) AS avg_ord_val
FROM dirty_cafe_sales1;

-- 2. Menu Winners & Losers (Product Performance):
-- Rank all menu items from highest to lowest total revenue. Show total units sold, total revenue, and percentage share of overall revenue for each item.
SELECT Item , 
SUM(Quantity) AS tot_units_sold ,
SUM(`Total Spent`) AS tot_revenue ,
(ROUND(SUM(`Total Spent`) * 100 / SUM(SUM(`Total Spent`)) OVER()  , 2))  AS percentage_share
FROM dirty_cafe_sales1
GROUP BY Item
ORDER BY tot_revenue DESC;

-- 3. In-Store vs. Takeaway Performance:
-- How do our 'In-store' and 'Takeaway' channels compare in terms of total orders, total revenue, and average spend per transaction?
SELECT Location ,
COUNT(`Transaction ID`) AS tot_ords ,
SUM(`Total Spent`) AS tot_revenue ,
AVG(`Total Spent`) AS avg_spent
FROM dirty_cafe_sales1
WHERE Location IS NOT NULL
GROUP BY Location;

-- 4. Payment Method Preferences:
-- Which payment methods ('Cash', 'Credit Card', 'Digital Wallet') are customers using most often, and does the average order value change depending on how they pay?
SELECT `Payment Method` ,
COUNT(`Transaction ID`) AS num_customers ,
AVG(`Total Spent`) AS avg_order_value
FROM dirty_cafe_sales1
WHERE `Payment Method` IS NOT NULL
GROUP BY `Payment Method` ;

-- 5. Monthly Sales Trend & Rolling Revenue (Window Function):
-- Show our month-by-month revenue (YYYY-MM) alongside a cumulative rolling revenue total so we can see how sales grew over the year.
WITH monthly_sales AS
(SELECT SUBSTRING(`Transaction Date` , 1 , 7) months , 
SUM(`Total Spent`) AS month_revenue
FROM dirty_cafe_sales1
WHERE `Transaction Date` IS NOT NULL
GROUP BY SUBSTRING(`Transaction Date` , 1 , 7)  )
SELECT * ,
SUM(month_revenue) OVER(ORDER BY months) rolling_revenue
FROM monthly_sales;

-- 6. Best & Worst Months (CTE + RANK):
-- Which 3 months generated the highest revenue, and which 3 months were our slowest?
WITH monthly_sales AS
(SELECT 
SUBSTRING(`Transaction Date` , 1 , 7) months , 
SUM(`Total Spent`) AS month_revenue ,
RANK() OVER( ORDER BY SUM(`Total Spent`) DESC) AS best_rank ,
RANK() OVER( ORDER BY SUM(`Total Spent`) ASC) AS worst_rank
FROM dirty_cafe_sales1
WHERE `Transaction Date` IS NOT NULL
GROUP BY SUBSTRING(`Transaction Date` , 1 , 7) 
ORDER BY SUM(`Total Spent`) DESC )
SELECT months ,
month_revenue
FROM monthly_sales
WHERE best_rank <= 3 OR worst_rank <= 3;
 
-- 7. Day-of-Week Staffing Insights (DAYNAME):
-- Which days of the week (Monday through Sunday) bring in the highest order volume and revenue so we know when to schedule extra baristas?
SELECT DAYNAME(`Transaction Date`)  days_of_week  ,
SUM(Quantity) order_volume ,
SUM(`Total Spent`) order_revenue
FROM dirty_cafe_sales1
WHERE `Transaction Date` IS NOT NULL
GROUP BY DAYNAME(`Transaction Date`)
ORDER BY order_volume DESC ;

-- 8. Top-Selling Item Per Month (Chained CTEs + DENSE_RANK):
-- For each month (YYYY-MM), which single menu item generated the most revenue? Show the month, item name, monthly revenue, and rank.
WITH menu_revenue AS
(SELECT SUBSTRING(`Transaction Date` ,1,7) `Month` , 
 Item ,
 SUM(`Total Spent`) tot_revenue ,
 DENSE_RANK () OVER(PARTITION BY SUBSTRING(`Transaction Date` ,1,7) ORDER BY  SUM(`Total Spent`) DESC) ranking
FROM dirty_cafe_sales1
WHERE Item IS NOT NULL AND `Transaction Date` IS NOT NULL
GROUP BY Item , SUBSTRING(`Transaction Date` ,1,7)
ORDER BY SUBSTRING(`Transaction Date` ,1,7) ,  ranking
)
SELECT * 
FROM menu_revenue 
WHERE ranking = 1 
;
