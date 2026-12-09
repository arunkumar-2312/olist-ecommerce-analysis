-- Business question: Who are the top sellers, and which carry quality risk?
-- Assumption: delivered orders only; sellers with at least 30 orders

USE olist;

WITH rev AS (
  SELECT order_id, AVG(review_score) AS review_score
  FROM order_reviews
  GROUP BY order_id
),
seller_stats AS (
  SELECT oi.seller_id,
         COUNT(DISTINCT oi.order_id) AS orders,
         SUM(oi.price)               AS revenue,
         AVG(r.review_score)         AS avg_review
  FROM order_items oi
  JOIN orders o ON oi.order_id = o.order_id
  JOIN rev r    ON o.order_id = r.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY oi.seller_id
  HAVING COUNT(DISTINCT oi.order_id) >= 30
)
SELECT seller_id,
       orders,
       ROUND(revenue, 0)    AS revenue,
       ROUND(avg_review, 2) AS avg_review,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM seller_stats
ORDER BY revenue_rank
LIMIT 20;