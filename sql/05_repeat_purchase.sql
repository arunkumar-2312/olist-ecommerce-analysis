-- Business question: What share of customers come back to buy again?
-- Assumption: delivered orders only; customer identity = customer_unique_id

USE olist;

WITH cust_orders AS (
  SELECT c.customer_unique_id,
         COUNT(DISTINCT o.order_id) AS n_orders
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT COUNT(*)                  AS total_customers,
       SUM(n_orders > 1)         AS repeat_customers,
       ROUND(100 * SUM(n_orders > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM cust_orders;