-- Q6 [Customer Retention]: Classify customers into 'One-Time Buyers' (1 completed order)
-- vs. 'Repeat Buyers' (2+ completed orders) and compare their Average Order Value (AOV).

WITH order_net AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * p.selling_price) - IFNULL(o.discount_amount, 0) AS net_val
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.order_id, o.customer_id, o.discount_amount
),
cust_orders AS (
    SELECT customer_id, COUNT(*) AS ord_cnt, SUM(net_val) AS spend
    FROM order_net
    GROUP BY customer_id
)
SELECT
    CASE WHEN ord_cnt = 1 THEN 'One-Time Buyer' ELSE 'Repeat Buyer' END AS buyer_type,
    COUNT(*) AS customers_cnt,
    ROUND(SUM(spend) / SUM(ord_cnt), 2) AS avg_order_value
FROM cust_orders
GROUP BY buyer_type;
