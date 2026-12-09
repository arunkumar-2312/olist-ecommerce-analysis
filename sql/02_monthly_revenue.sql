-- Business question: How is revenue growing month over month?
-- Assumption: delivered orders only, Jan 2017 to Aug 2018

USE olist;

WITH monthly AS (
  SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
         SUM(oi.price)               AS revenue,
         COUNT(DISTINCT o.order_id)  AS orders
  FROM orders o
  JOIN order_items oi ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY month
)
SELECT month,
       ROUND(revenue, 0) AS revenue,
       orders,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;
