-- Business question: Which categories drive most of the revenue?
-- Assumption: delivered orders only, revenue = SUM(price)

USE olist;

WITH cat_rev AS (
  SELECT COALESCE(t.product_category_name_english, 'unknown') AS category,
         SUM(oi.price) AS revenue
  FROM order_items oi
  JOIN orders o   ON oi.order_id = o.order_id
  JOIN products p ON oi.product_id = p.product_id
  LEFT JOIN category_translation t
         ON p.product_category_name = t.product_category_name
  WHERE o.order_status = 'delivered'
  GROUP BY category
)
SELECT category,
       ROUND(revenue, 0) AS revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 2) AS pct_of_total,
       ROUND(100 * SUM(revenue) OVER (ORDER BY revenue DESC)
             / SUM(revenue) OVER (), 2) AS cumulative_pct
FROM cat_rev
ORDER BY revenue DESC
LIMIT 15;