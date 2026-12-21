-- Q5 [Return Rate Alert]: Which product categories and cities have a return rate above 15%?
-- (Return Rate = Returned Orders / Total Non-Cancelled Orders * 100)
-- By Category

USE urbanbasket;
SELECT
    p.category,
    COUNT(DISTINCT CASE WHEN o.order_status = 'Returned' THEN o.order_id END) AS returned_orders,
    COUNT(DISTINCT CASE WHEN o.order_status <> 'Cancelled' THEN o.order_id END) AS non_cancelled_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN o.order_status = 'Returned' THEN o.order_id END) * 100.0
        / COUNT(DISTINCT CASE WHEN o.order_status <> 'Cancelled' THEN o.order_id END),
        2
    ) AS return_rate_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
HAVING return_rate_pct > 15.00
ORDER BY return_rate_pct DESC;

-- By City
SELECT
    c.city,
    COUNT(DISTINCT CASE WHEN o.order_status = 'Returned' THEN o.order_id END) AS returned_orders,
    COUNT(DISTINCT CASE WHEN o.order_status <> 'Cancelled' THEN o.order_id END) AS non_cancelled_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN o.order_status = 'Returned' THEN o.order_id END) * 100.0
        / COUNT(DISTINCT CASE WHEN o.order_status <> 'Cancelled' THEN o.order_id END),
        2
    ) AS return_rate_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.city
HAVING return_rate_pct > 15.00
ORDER BY return_rate_pct DESC;
