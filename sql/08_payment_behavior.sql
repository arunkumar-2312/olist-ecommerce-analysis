-- Business question: How do customers pay, and how much do they use installments?
-- Assumption: all payment rows included, grouped by payment type

USE olist;

SELECT payment_type,
       COUNT(DISTINCT order_id)             AS orders,
       ROUND(AVG(payment_value), 2)         AS avg_payment,
       ROUND(AVG(payment_installments), 1)  AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY orders DESC;