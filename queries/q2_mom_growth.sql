-- Q2 [MoM Growth]: Track Month-over-Month (MoM) Net Revenue and % growth for 2026
-- (Completed orders only) to spot seasonal slowdowns.

WITH order_net AS (
SELECT o.order_id,
	DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
	SUM(oi.quantity * p.selling_price) - COALESCE(o.discount_amount, 0) AS net_order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'Completed' AND YEAR(o.order_date) = 2026
    GROUP BY o.order_id, DATE_FORMAT(o.order_date, '%Y-%m'), o.discount_amount
),
monthly_rev AS (
    SELECT order_month,
        ROUND(SUM(net_order_value), 2) AS net_revenue
        FROM order_net
    GROUP BY order_month
)
SELECT
    order_month, net_revenue,
    LAG(net_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(
        (net_revenue - LAG(net_revenue) OVER (ORDER BY order_month)) * 100.0
        / NULLIF(LAG(net_revenue) OVER (ORDER BY order_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_rev
ORDER BY order_month;
