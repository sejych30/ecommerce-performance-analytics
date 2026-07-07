USE ecommerce_analytics;

-- 1. Revenue and order trend by month
SELECT 
    order_year_month,
    ROUND(SUM(total_item_value), 2) AS monthly_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_final
GROUP BY order_year_month
ORDER BY order_year_month;

-- 2. Top product categories by revenue and review score
SELECT 
    product_category_name_english,
    ROUND(SUM(total_item_value), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM ecommerce_final
WHERE has_review = 1
GROUP BY product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;

-- 3. Delivery performance by customer state
SELECT 
    customer_state,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(delivery_days), 2) AS average_delivery_days,
    ROUND(
        SUM(CASE WHEN is_late = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_rate_percentage
FROM ecommerce_final
GROUP BY customer_state
ORDER BY late_delivery_rate_percentage DESC;

-- 4. Review score comparison for on-time vs late orders
SELECT 
    is_late,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM ecommerce_final
WHERE has_review = 1
GROUP BY is_late;

-- 5. Review category distribution
SELECT 
    review_category,
    COUNT(DISTINCT order_id) AS total_orders
FROM ecommerce_final
GROUP BY review_category
ORDER BY total_orders DESC;

-- 6. Top seller performance
SELECT 
    seller_id,
    seller_state,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(total_item_value), 2) AS total_revenue,
    ROUND(AVG(delivery_days), 2) AS average_delivery_days,
    ROUND(
        SUM(CASE WHEN is_late = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_rate_percentage,
    ROUND(AVG(CASE WHEN has_review = 1 THEN review_score END), 2) AS average_review_score
FROM ecommerce_final
GROUP BY seller_id, seller_state
HAVING COUNT(DISTINCT order_id) >= 100
ORDER BY total_revenue DESC
LIMIT 10;

-- 7. Payment method usage
SELECT 
    payment_type,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_installments), 2) AS average_installments
FROM ecommerce_final
GROUP BY payment_type
ORDER BY total_orders DESC;

-- 8. Payment installment behaviour
SELECT 
    payment_installments,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(payment_value), 2) AS average_payment_value
FROM ecommerce_final
GROUP BY payment_installments
ORDER BY payment_installments;