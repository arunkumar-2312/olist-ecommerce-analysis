-- Business question: Does late delivery hurt customer satisfaction?
-- Assumption: delivered orders with a delivery date; late = delivered after estimated date

USE olist;

WITH rev AS (
  SELECT order_id, AVG(review_score) AS review_score
  FROM order_reviews
  GROUP BY order_id
),
delivery AS (
  SELECT order_id,
         DATEDIFF(order_delivered_customer_date, order_purchase_timestamp) AS delivery_days,
         CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
              THEN 'Late' ELSE 'On time' END AS delivery_status
  FROM orders
  WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NOT NULL
)
SELECT d.delivery_status,
       COUNT(*)                        AS orders,
       ROUND(AVG(d.delivery_days), 1)  AS avg_delivery_days,
       ROUND(AVG(r.review_score), 2)   AS avg_review_score
FROM delivery d
JOIN rev r ON d.order_id = r.order_id
GROUP BY d.delivery_status;