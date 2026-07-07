USE ecommerce_analytics;

-- 1. Total rows in final table
SELECT COUNT(*) AS total_rows
FROM ecommerce_final;

-- 2. Total revenue
SELECT 
    ROUND(SUM(total_item_value), 2) AS total_revenue
FROM ecommerce_final;

-- 3. Total orders
SELECT 
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_final;

-- 4. Average order value
SELECT 
    ROUND(SUM(total_item_value) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM ecommerce_final;

-- 5. Average review score, excluding no-review records
SELECT 
    ROUND(AVG(review_score), 2) AS average_review_score
FROM ecommerce_final
WHERE has_review = 1;

-- 6. Late delivery rate
SELECT 
    ROUND(
        SUM(CASE WHEN is_late = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
        2
    ) AS late_delivery_rate_percentage
FROM ecommerce_final;

-- 7. Monthly revenue trend
SELECT 
    order_year_month,
    ROUND(SUM(total_item_value), 2) AS monthly_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_final
GROUP BY order_year_month
ORDER BY order_year_month;

-- 8. Top 10 product categories by revenue
SELECT 
    product_category_name_english,
    ROUND(SUM(total_item_value), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_final
GROUP BY product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

-- 9. Revenue by customer state
SELECT 
    customer_state,
    ROUND(SUM(total_item_value), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_final
GROUP BY customer_state
ORDER BY total_revenue DESC;

-- 10. Payment method usage
SELECT 
    payment_type,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM ecommerce_final
GROUP BY payment_type
ORDER BY total_orders DESC;