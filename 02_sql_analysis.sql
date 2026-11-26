-- ============================================================
-- Olist E-Commerce: Supply Chain & Customer Churn Analytics
-- Database: olist_ecommerce (MySQL)
-- ============================================================

USE olist_ecommerce;

-- ------------------------------------------------------------
-- Query 1: Customer Retention & Repeat Purchase Rate
-- ------------------------------------------------------------
WITH customer_orders AS (
    SELECT 
        customer_unique_id,
        COUNT(order_id) AS total_orders
    FROM orders
    WHERE order_status = 'delivered'
    GROUP BY customer_unique_id
)
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
        2
    ) AS repeat_rate_pct
FROM customer_orders;


-- ------------------------------------------------------------
-- Query 2: Impact of Late Deliveries on Customer Review Scores
-- ------------------------------------------------------------
SELECT 
    CASE 
        WHEN o.days_late > 0 THEN 'Late Delivery'
        ELSE 'On-Time / Early'
    END AS delivery_status,
    COUNT(o.order_id) AS total_orders,
    ROUND(COUNT(o.order_id) * 100.0 / SUM(COUNT(o.order_id)) OVER(), 2) AS pct_of_orders,
    ROUND(AVG(o.delivery_days), 1) AS avg_delivery_days,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
INNER JOIN reviews r 
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.days_late IS NOT NULL
GROUP BY delivery_status;


-- ------------------------------------------------------------
-- Query 3: Regional Delivery Bottlenecks (States with 500+ Orders)
-- ------------------------------------------------------------
SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.days_late > 0 THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN o.days_late > 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(o.order_id), 
        2
    ) AS late_delivery_rate_pct,
    ROUND(AVG(o.delivery_days), 1) AS avg_delivery_days
FROM orders o
INNER JOIN customers c 
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.days_late IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(o.order_id) >= 500
ORDER BY late_delivery_rate_pct DESC;


-- ------------------------------------------------------------
-- Query 4: Customer Lifetime Value (Repeat vs. One-Time Buyers)
-- ------------------------------------------------------------
WITH customer_spend AS (
    SELECT 
        o.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(p.payment_value) AS total_spend
    FROM orders o
    INNER JOIN payments p 
        ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.customer_unique_id
)
SELECT 
    CASE 
        WHEN total_orders > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_spend), 2) AS total_revenue,
    ROUND(SUM(total_spend) * 100.0 / SUM(SUM(total_spend)) OVER(), 2) AS pct_of_revenue,
    ROUND(AVG(total_spend), 2) AS avg_customer_spend
FROM customer_spend
GROUP BY customer_segment;