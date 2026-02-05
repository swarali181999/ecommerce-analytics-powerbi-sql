create database OperationsDb;

USE OperationsDb;

show tables;

describe orders;
describe order_item_refunds;
describe order_items;
describe products;
describe website_pageviews;
describe website_sessions;

-- Total Orders
SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM orders;

-- Total Revenue
SELECT
    SUM(price_usd) AS total_revenue
FROM orders;

-- Total Website Session
SELECT
    COUNT(website_session_id) AS total_sessions
FROM website_sessions;

-- Total revenue and total orders by year

SELECT
    YEAR(STR_TO_DATE(o.created_at, '%d-%m-%Y %H:%i')) AS OrderYear,
    COUNT(DISTINCT o.order_id) AS TotalOrders,
    SUM(o.price_usd) AS TotalRevenue
FROM orders o
GROUP BY OrderYear
ORDER BY OrderYear;

-- Revenue by product
SELECT
    p.product_name,
    SUM(oi.price_usd) AS ProductRevenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY ProductRevenue DESC;

-- Orders by marketing channel
SELECT
    COALESCE(ws.utm_source, 'Direct / Unknown') AS utm_source,
    COUNT(DISTINCT o.order_id) AS TotalOrders,
    SUM(o.price_usd) AS Revenue
FROM orders o
JOIN website_sessions ws
    ON o.website_session_id = ws.website_session_id
GROUP BY COALESCE(ws.utm_source, 'Direct / Unknown')
ORDER BY Revenue DESC;

-- Sessions vs Order by Year
SELECT 
    YEAR(ws.created_at) AS year,
    COUNT(DISTINCT ws.website_session_id) AS TotalSessions,
    COUNT(DISTINCT o.order_id) AS TotalOrders
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY YEAR(ws.created_at)
ORDER BY year;

-- Session Trend
SELECT
    YEAR(created_at) AS year,
    MONTH(created_at) AS month,
    COUNT(DISTINCT website_session_id) AS total_sessions
FROM website_sessions
GROUP BY YEAR(created_at), MONTH(created_at)
ORDER BY year, month;

-- Orders Trend
SELECT
    YEAR(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')) AS year,
    MONTH(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')) AS month,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY 
    YEAR(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')),
    MONTH(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i'))
ORDER BY year, month;

-- Session to Order Conversion rate
SELECT
    YEAR(ws.created_at) AS year,
    MONTH(ws.created_at) AS month,
    COUNT(DISTINCT o.order_id) * 1.0 
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0) AS conversion_rate
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY YEAR(ws.created_at), MONTH(ws.created_at)
ORDER BY year, month;

-- Marketing Channel Performance
SELECT
    COALESCE(utm_source, 'Direct / Unknown') AS utm_source,
    COUNT(DISTINCT website_session_id) AS total_sessions
FROM website_sessions
GROUP BY COALESCE(utm_source, 'Direct / Unknown')
ORDER BY total_sessions DESC;

-- Revenue Per Order
SELECT
    SUM(price_usd) * 1.0 / COUNT(DISTINCT order_id) AS revenue_per_order
FROM orders;

-- Revenue Per Session
SELECT
    SUM(o.price_usd) * 1.0 
        / COUNT(DISTINCT ws.website_session_id) AS revenue_per_session
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id;
    
-- Revenue by Product
SELECT
    p.product_name,
    SUM(oi.price_usd) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_revenue DESC;

-- Quarter based analysis
SELECT
    YEAR(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')) AS year,
    QUARTER(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')) AS quarter,
    SUM(price_usd) AS revenue
FROM orders
GROUP BY
    YEAR(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')),
    QUARTER(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i'))
ORDER BY year, quarter;

-- MOM Revenue Growth
WITH monthly_revenue AS (
    SELECT
        YEAR(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')) AS year,
        MONTH(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')) AS month,
        SUM(price_usd) AS revenue
    FROM orders
    GROUP BY
        YEAR(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i')),
        MONTH(STR_TO_DATE(created_at, '%d-%m-%Y %H:%i'))
),
revenue_with_lag AS (
    SELECT
        year,
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY year, month) AS prev_month_revenue
    FROM monthly_revenue
)
SELECT
    year,
    month,
    revenue,
    prev_month_revenue,
    ROUND(
        (revenue - prev_month_revenue) / prev_month_revenue * 100,
        2
    ) AS mom_revenue_growth_pct
FROM revenue_with_lag
ORDER BY year, month;

















