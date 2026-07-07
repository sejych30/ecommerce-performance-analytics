USE ecommerce_analytics;

DROP TABLE IF EXISTS ecommerce_final;

CREATE TABLE ecommerce_final (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_year INT,
    order_month INT,
    order_year_month VARCHAR(10),
    delivery_days DECIMAL(10,2),
    estimated_delivery_days INT,
    delivery_delay_days DECIMAL(10,2),
    is_late BOOLEAN,

    customer_unique_id VARCHAR(50),
    customer_city VARCHAR(100),
    customer_state VARCHAR(10),

    product_id VARCHAR(50),
    product_category_name_english VARCHAR(100),
    seller_id VARCHAR(50),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10),

    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    total_item_value DECIMAL(10,2),
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2),

    review_score INT,
    review_category VARCHAR(30),
    has_review BOOLEAN
);