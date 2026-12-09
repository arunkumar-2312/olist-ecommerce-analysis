# Data Assumptions & Cleaning Decisions

1. **Scope of orders:** Only orders with `order_status = 'delivered'` are used for revenue and delivery analysis. Canceled, unavailable and in-transit orders are excluded.

2. **Time window:** Trend analysis covers Jan 2017 to Aug 2018. Late 2016 has very few orders and the data after Aug 2018 drops off sharply, so including them would distort growth rates.

3. **Revenue definition:** Revenue = `SUM(price)` from `order_items`. Freight is excluded.

4. **Customer identity:** `customer_id` is unique per order, so repeat-customer analysis uses `customer_unique_id`.

5. **Multiple reviews:** About 547 orders have more than one review. Review scores are averaged per order before joining, to avoid duplicating rows.

6. **Missing delivery dates:** About 8 delivered orders have no delivery date. They are excluded from delivery-time analysis.

7. **Missing categories:** About 610 products have no category. They are grouped as `unknown` in category analysis.

8. **Tools:** MySQL 8.0 for analysis, Power BI for the dashboard.

9. **Payments:** 3 payment rows with type `not_defined` and value 0 are excluded. Average payment is per payment row, not per order. One order can use several payment types, so order counts by payment type do not sum to total orders.

10. **Late delivery definition:** An order is Late if `order_delivered_customer_date` is later than `order_estimated_delivery_date`. The SQL result (7,661 late orders) counts only orders that also have a review; the dashboard (7,826 late orders, 8.11%) counts every late order.

11. **Seller analysis:** Only sellers with at least 30 delivered orders are included, to avoid judging sellers on tiny samples.
