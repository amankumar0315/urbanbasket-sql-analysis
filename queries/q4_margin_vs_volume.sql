-- Q4 [Margin vs. Volume Trap]: Identify products that rank in the Top 5 by units sold
-- but generate less than a 45% net profit margin after order discounts.

WITH order_gross AS (
    SELECT
        o.order_id,
        COALESCE(o.discount_amount, 0) AS discount_amount,
        SUM(oi.quantity * p.selling_price) AS order_gross_val
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.order_id, o.discount_amount
),
item_metrics AS (
    SELECT p.product_id, p.product_name, p.category,
        SUM(oi.quantity) AS units_sold, SUM(oi.quantity * p.selling_price) AS gross_rev,
        SUM(oi.quantity * p.unit_cost) AS total_cost,
        SUM(
            CASE
                WHEN og.order_gross_val > 0
                THEN og.discount_amount * ((oi.quantity * p.selling_price) * 1.0 / og.order_gross_val)
                ELSE 0
            END
        ) AS allocated_discount
    FROM order_gross og
    JOIN order_items oi ON og.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.product_name, p.category
),
ranked_products AS (
    SELECT
        product_id, product_name, category, units_sold,
        RANK() OVER (ORDER BY units_sold DESC) AS vol_rank,
        ROUND(gross_rev - allocated_discount, 2) AS net_revenue,
        ROUND(total_cost, 2) AS total_cost,
        ROUND((gross_rev - allocated_discount) - total_cost, 2) AS net_profit,
        ROUND(
            ((gross_rev - allocated_discount) - total_cost) * 100.0
            / NULLIF(gross_rev - allocated_discount, 0),
            2
        ) AS net_profit_margin_pct
    FROM item_metrics
)
SELECT
product_id, product_name, category, units_sold, vol_rank, net_revenue, total_cost, net_profit, net_profit_margin_pct
FROM ranked_products
WHERE vol_rank <= 5
  AND net_profit_margin_pct < 45.00
ORDER BY vol_rank, product_id;
