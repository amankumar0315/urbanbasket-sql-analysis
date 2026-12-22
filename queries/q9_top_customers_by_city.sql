-- Q9 [Top Customers by City]: Find the top 2 highest-spending customers in each city
-- based on Completed orders (Use DENSE_RANK or ROW_NUMBER).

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
ranked_cust AS (
    SELECT
        c.city,
        c.full_name,
        ROUND(SUM(onw.net_val), 2) AS total_spend,
        DENSE_RANK() OVER (PARTITION BY c.city ORDER BY SUM(onw.net_val) DESC) AS city_rank
    FROM customers c
    JOIN order_net onw ON c.customer_id = onw.customer_id
    GROUP BY c.city, c.customer_id, c.full_name
)
SELECT city, city_rank, full_name, total_spend
FROM ranked_cust
WHERE city_rank <= 2
ORDER BY city, city_rank;
