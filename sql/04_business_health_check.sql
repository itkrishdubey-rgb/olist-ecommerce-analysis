-- =====================================================
-- Olist E-commerce: Business Health Check (MySQL)
-- Author: Krish Pravin Dubey
-- Database: olist
-- =====================================================

USE olist;

-- Q1: How big is the business? (delivered orders only)
SELECT
    COUNT(DISTINCT o.order_id)            AS total_orders,
    COUNT(DISTINCT c.customer_unique_id)  AS total_customers,
    ROUND(SUM(p.payment_value), 2)        AS total_revenue,
    ROUND(SUM(p.payment_value) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments  p ON o.order_id    = p.order_id
WHERE o.order_status = 'delivered';

-- Q2: Is the business growing month by month?
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id)                       AS orders,
    ROUND(SUM(p.payment_value), 2)                   AS revenue
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;

-- Q3: Which product categories make the most money? (item price, excl. freight)
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(DISTINCT oi.order_id)  AS orders,
    ROUND(SUM(oi.price), 2)      AS product_revenue
FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY product_revenue DESC
LIMIT 10;

-- Q4: Which states bring the most customers and revenue?
SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS customers,
    COUNT(DISTINCT o.order_id)           AS orders,
    ROUND(SUM(p.payment_value), 2)       AS revenue,
    ROUND(100 * SUM(p.payment_value) / SUM(SUM(p.payment_value)) OVER (), 2) AS revenue_share_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments  p ON o.order_id    = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- Q5: How fast do we deliver, and how often are we late?
SELECT
    COUNT(*) AS delivered_orders,
    ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS avg_delivery_days,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
    ROUND(100 * AVG(order_delivered_customer_date > order_estimated_delivery_date), 2) AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- Q6: Late vs on-time: how do review scores compare?
WITH delivery AS (
    SELECT
        order_id,
        CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
             THEN 'Late' ELSE 'On time' END AS delivery_status
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
)
SELECT
    d.delivery_status,
    COUNT(*)                                  AS reviews,
    ROUND(AVG(r.review_score), 2)             AS avg_review_score,
    ROUND(100 * AVG(r.review_score <= 2), 1)  AS bad_review_pct
FROM delivery d
JOIN reviews r ON d.order_id = r.order_id
GROUP BY d.delivery_status;

-- Q7: How do customers pay?
SELECT
    payment_type,
    COUNT(DISTINCT order_id)            AS orders,
    ROUND(SUM(payment_value), 2)        AS total_value,
    ROUND(AVG(payment_installments), 1) AS avg_installments,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM payments
GROUP BY payment_type
ORDER BY orders DESC;

-- Q8: How many customers come back?
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS num_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE WHEN num_orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
    COUNT(*) AS customers,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct
FROM customer_orders
GROUP BY customer_type;
