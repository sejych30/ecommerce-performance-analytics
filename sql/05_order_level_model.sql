-- Validated reporting model (SQLite). One row per order.
-- Many-to-many joins between items, payments and reviews inflate totals.
-- First aggregate each child table to order_id. Then join to orders.
DROP TABLE IF EXISTS order_fact;
CREATE TABLE order_fact AS
WITH payments_by_order AS (
    SELECT order_id, SUM(payment_value) AS paid_brl
    FROM payments
    GROUP BY order_id
),
items_by_order AS (
    SELECT order_id, SUM(price) AS item_value_brl,
           SUM(freight_value) AS freight_brl, COUNT(*) AS item_count
    FROM order_items
    GROUP BY order_id
),
reviews_by_order AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM reviews
    GROUP BY order_id
)
SELECT o.order_id, o.order_status, c.customer_state,
       DATE(o.order_purchase_timestamp) AS purchase_date,
       DATE(o.order_delivered_customer_date) AS delivery_date,
       DATE(o.order_estimated_delivery_date) AS promised_date,
       p.paid_brl, i.item_value_brl, i.freight_brl, i.item_count,
       r.review_score,
       CASE
           WHEN o.order_status = 'delivered'
             AND DATE(o.order_delivered_customer_date) IS NOT NULL
             AND DATE(o.order_estimated_delivery_date) IS NOT NULL
           THEN CASE WHEN DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)
                     THEN 1 ELSE 0 END
       END AS late_delivery
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN payments_by_order p ON p.order_id = o.order_id
LEFT JOIN items_by_order i ON i.order_id = o.order_id
LEFT JOIN reviews_by_order r ON r.order_id = o.order_id;
CREATE UNIQUE INDEX order_fact_order_id ON order_fact(order_id);
