USE olist;

CREATE OR REPLACE VIEW vw_payment_summary AS
SELECT payment_type,
       COUNT(DISTINCT order_id)      AS orders,
       ROUND(AVG(payment_value), 2)  AS avg_payment,
       ROUND(AVG(payment_installments), 1) AS avg_installments
FROM order_payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type;

CREATE OR REPLACE VIEW vw_customer_orders AS
SELECT c.customer_unique_id,
       COUNT(DISTINCT o.order_id) AS n_orders,
       CASE WHEN COUNT(DISTINCT o.order_id) > 1 THEN 'Repeat' ELSE 'One-time' END AS customer_type,
       SUM(oi.price) AS lifetime_revenue
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id;

SELECT * FROM vw_payment_summary;
SELECT customer_type, COUNT(*) FROM vw_customer_orders GROUP BY customer_type;