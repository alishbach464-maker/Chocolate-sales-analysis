-- SQL Sales Analysis: chocolate sales, Jan-Aug 2022
-- Author: Alishba Shahid
-- Data: sample-data-10mins.xlsx (1,094 transactions). Load sales.csv into the table below.
-- Standard SQL (CTEs and window functions): tested in SQLite; runs on PostgreSQL and MySQL 8+.

CREATE TABLE sales (
    sales_person  VARCHAR(50)  NOT NULL,
    country       VARCHAR(30)  NOT NULL,
    product       VARCHAR(60)  NOT NULL,
    sale_date     DATE         NOT NULL,
    sale_month    DATE         NOT NULL,   -- first day of the month
    amount        INTEGER      NOT NULL,   -- revenue in USD
    boxes_shipped INTEGER      NOT NULL
);

-- Q1. Headline KPIs
SELECT COUNT(*) AS transactions, SUM(amount) AS revenue, SUM(boxes_shipped) AS boxes,
       ROUND(AVG(amount), 0) AS avg_sale, ROUND(SUM(amount) * 1.0 / SUM(boxes_shipped), 2) AS revenue_per_box
FROM sales;

-- Q2. Revenue by country with share of total
SELECT country, SUM(amount) AS revenue,
       ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS pct_of_total
FROM sales GROUP BY country ORDER BY revenue DESC;

-- Q3. Top 5 products by revenue
SELECT product, SUM(amount) AS revenue, RANK() OVER (ORDER BY SUM(amount) DESC) AS revenue_rank
FROM sales GROUP BY product ORDER BY revenue DESC LIMIT 5;

-- Q4. Product efficiency: revenue per box shipped (highest first)
SELECT product, SUM(boxes_shipped) AS boxes, SUM(amount) AS revenue,
       ROUND(SUM(amount) * 1.0 / SUM(boxes_shipped), 2) AS revenue_per_box
FROM sales GROUP BY product ORDER BY revenue_per_box DESC;

-- Q5. Monthly revenue with month-over-month change
WITH monthly AS (
    SELECT sale_month, SUM(amount) AS revenue FROM sales GROUP BY sale_month
)
SELECT sale_month, revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY sale_month))
             / LAG(revenue) OVER (ORDER BY sale_month), 1) AS mom_change_pct
FROM monthly ORDER BY sale_month;

-- Q6. Running total of revenue by month
WITH monthly AS (
    SELECT sale_month, SUM(amount) AS revenue FROM sales GROUP BY sale_month
)
SELECT sale_month, revenue, SUM(revenue) OVER (ORDER BY sale_month) AS running_revenue
FROM monthly ORDER BY sale_month;

-- Q7. Best-selling product in each country
WITH ranked AS (
    SELECT country, product, SUM(amount) AS revenue,
           ROW_NUMBER() OVER (PARTITION BY country ORDER BY SUM(amount) DESC) AS rn
    FROM sales GROUP BY country, product
)
SELECT country, product, revenue FROM ranked WHERE rn = 1 ORDER BY revenue DESC;

-- Q8. Top sales person in each country
WITH ranked AS (
    SELECT country, sales_person, SUM(amount) AS revenue,
           RANK() OVER (PARTITION BY country ORDER BY SUM(amount) DESC) AS rnk
    FROM sales GROUP BY country, sales_person
)
SELECT country, sales_person, revenue FROM ranked WHERE rnk = 1 ORDER BY revenue DESC;

-- Q9. Sales people above the team average revenue
WITH rep AS (
    SELECT sales_person, SUM(amount) AS revenue FROM sales GROUP BY sales_person
)
SELECT sales_person, revenue FROM rep
WHERE revenue > (SELECT AVG(revenue) FROM rep) ORDER BY revenue DESC;

-- Q10. Large deals: transactions above 15,000 and who closed them
SELECT sales_person, country, product, sale_date, amount
FROM sales WHERE amount > 15000 ORDER BY amount DESC;
