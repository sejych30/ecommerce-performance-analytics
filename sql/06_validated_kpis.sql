-- Each named query produces an aggregate CSV. No row-level data is published.
-- name: kpis
SELECT COUNT(*) AS order_records,
       SUM(CASE WHEN order_status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
       SUM(CASE WHEN order_status = 'delivered' AND paid_brl IS NOT NULL THEN 1 ELSE 0 END) AS paid_delivered_orders,
       ROUND(SUM(CASE WHEN order_status = 'delivered' THEN paid_brl END), 2) AS delivered_paid_brl,
       ROUND(AVG(CASE WHEN order_status = 'delivered' THEN paid_brl END), 2) AS average_order_payment_brl,
       ROUND(AVG(CASE WHEN order_status = 'delivered' THEN review_score END), 4) AS average_order_review,
       COUNT(late_delivery) AS dated_delivered_orders,
       SUM(late_delivery) AS late_orders,
       ROUND(100.0 * AVG(late_delivery), 4) AS late_rate_pct
FROM order_fact;

-- name: monthly_performance
SELECT SUBSTR(purchase_date, 1, 7) AS month,
       COUNT(*) AS delivered_orders,
       COUNT(paid_brl) AS paid_orders,
       ROUND(SUM(paid_brl), 2) AS payment_value_brl
FROM order_fact
WHERE order_status = 'delivered' AND purchase_date IS NOT NULL
GROUP BY month ORDER BY month;

-- name: category_performance
-- Item-level metric: product price only, excluding freight and payment records.
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       COUNT(*) AS items,
       COUNT(DISTINCT i.order_id) AS distinct_orders,
       ROUND(SUM(i.price), 2) AS item_value_brl
FROM order_items i
JOIN orders o ON i.order_id = o.order_id
LEFT JOIN products p ON p.product_id = i.product_id
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category ORDER BY item_value_brl DESC;

-- name: delivery_reviews
SELECT CASE late_delivery WHEN 1 THEN 'Late' ELSE 'On time' END AS delivery_status,
       COUNT(*) AS dated_orders,
       COUNT(review_score) AS reviewed_orders,
       ROUND(AVG(review_score), 4) AS average_order_review
FROM order_fact
WHERE late_delivery IS NOT NULL
GROUP BY late_delivery ORDER BY late_delivery;

-- name: regional_delivery
SELECT customer_state AS state,
       COUNT(*) AS delivered_orders,
       COUNT(late_delivery) AS dated_orders,
       SUM(late_delivery) AS late_orders,
       ROUND(100.0*AVG(late_delivery), 4) AS late_rate_pct,
       ROUND(AVG(review_score), 4) AS average_order_review
FROM order_fact
WHERE order_status = 'delivered'
GROUP BY customer_state ORDER BY late_orders DESC;

-- name: payment_methods
-- Each transaction is included once. Orders can use multiple payment types,
-- so the distinct-order counts by method cannot be added.
SELECT p.payment_type,
       COUNT(DISTINCT p.order_id) AS distinct_orders,
       COUNT(*) AS payment_transactions,
       ROUND(SUM(p.payment_value), 2) AS payment_value_brl
FROM payments p JOIN orders o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type ORDER BY distinct_orders DESC;

-- name: quality_checks
SELECT (SELECT COUNT(*) FROM orders) AS source_orders,
       COUNT(*) AS order_fact_rows,
       COUNT(DISTINCT order_id) AS distinct_order_fact_ids,
       SUM(CASE WHEN order_status = 'delivered' AND paid_brl IS NULL THEN 1 ELSE 0 END) AS missing_payments,
       SUM(CASE WHEN order_status = 'delivered' AND late_delivery IS NULL THEN 1 ELSE 0 END) AS missing_delivery_dates,
       SUM(CASE WHEN order_status = 'delivered' AND review_score IS NULL THEN 1 ELSE 0 END) AS missing_reviews,
       ROUND((SELECT SUM(p.payment_value) FROM payments p JOIN orders o ON p.order_id = o.order_id
              WHERE o.order_status = 'delivered'), 2) AS source_delivered_paid_brl,
       ROUND(SUM(CASE WHEN order_status = 'delivered' THEN paid_brl END), 2) AS fact_delivered_paid_brl
FROM order_fact;
