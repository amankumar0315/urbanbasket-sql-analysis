-- Q3 [YoY Comparison]: Compare Jan–Oct 2025 vs. Jan–Oct 2026 Net Revenue and Order Count
-- by Product Category to evaluate Year-over-Year (YoY) category performance.	

WITH order_gross AS (
    SELECT
        o.order_id,
        YEAR(o.order_date) AS yr,
        COALESCE(o.discount_amount, 0) AS discount_amount,
        SUM(oi.quantity * p.selling_price) AS order_gross_val
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'Completed'
      AND MONTH(o.order_date) BETWEEN 1 AND 10
      AND YEAR(o.order_date) IN (2025, 2026)
    GROUP BY o.order_id, YEAR(o.order_date), o.discount_amount
),
item_net AS (
    SELECT
        p.category,
        og.yr,
        og.order_id,
        (oi.quantity * p.selling_price) -
        CASE
            WHEN og.order_gross_val > 0
            THEN og.discount_amount * ((oi.quantity * p.selling_price) * 1.0 / og.order_gross_val)
            ELSE 0
        END AS item_net_rev
    FROM order_gross og
    JOIN order_items oi ON og.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
),
cat_yr AS (
    SELECT
        category,
        yr,
        COUNT(DISTINCT order_id) AS orders_cnt,
        ROUND(SUM(item_net_rev), 2) AS net_rev
    FROM item_net
    GROUP BY category, yr
)
SELECT
    c26.category,
    c25.orders_cnt AS orders_2025,
    c26.orders_cnt AS orders_2026,
    c25.net_rev AS rev_2025,
    c26.net_rev AS rev_2026,
    ROUND(c26.net_rev - c25.net_rev, 2) AS yoy_change,
    ROUND((c26.net_rev - c25.net_rev) * 100.0 / NULLIF(c25.net_rev, 0), 2) AS yoy_growth_pct
FROM (SELECT * FROM cat_yr WHERE yr = 2026) c26
JOIN (SELECT * FROM cat_yr WHERE yr = 2025) c25
  ON c26.category = c25.category
ORDER BY c26.category;
