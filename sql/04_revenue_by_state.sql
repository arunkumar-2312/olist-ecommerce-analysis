-- Business question: Which states drive revenue, and how concentrated is it?
-- Assumption: delivered orders only, grouped by customer state

USE olist;

SELECT c.customer_state,
       COUNT(DISTINCT o.order_id)      AS orders,
       ROUND(SUM(oi.price), 0)         AS revenue,
       ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 1) AS pct_revenue,
       ROUND(100 * SUM(SUM(oi.price)) OVER (ORDER BY SUM(oi.price) DESC)
             / SUM(SUM(oi.price)) OVER (), 1) AS cumulative_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;