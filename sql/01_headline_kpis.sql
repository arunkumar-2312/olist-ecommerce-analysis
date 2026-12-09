-- Business question: What are the headline KPIs for delivered orders?
-- Assumption: revenue = SUM(price), excludes freight

USE olist;

SELECT COUNT(DISTINCT o.order_id)           AS total_orders,
       COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
       ROUND(SUM(oi.price), 2)              AS total_revenue,
       ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered';  