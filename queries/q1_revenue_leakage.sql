-- Q1 [Revenue Leakage]: Management noticed high top-line sales, but cash flow is tight.
-- Calculate Gross Revenue, Total Discounts, Cancelled/Returned Value, and Net Realized Revenue.

WITH order_gross AS (
SELECT o.order_id, o.order_status,
        COALESCE(o.discount_amount, 0) AS discount_amount,
        SUM(oi.quantity * p.selling_price) AS gross_order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.order_id, o.order_status, o.discount_amount
)
SELECT
    ROUND(SUM(gross_order_value), 2) AS gross_revenue_all_orders,
    ROUND(SUM(CASE WHEN order_status = 'Completed' THEN gross_order_value ELSE 0 END), 2) AS completed_gross_value,
    ROUND(SUM(CASE WHEN order_status = 'Completed' THEN discount_amount ELSE 0 END), 2) AS completed_discounts,
    ROUND(SUM(CASE WHEN order_status = 'Completed' THEN gross_order_value - discount_amount ELSE 0 END), 2) AS net_realized_revenue,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN gross_order_value ELSE 0 END), 2) AS cancelled_gross_value,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN gross_order_value ELSE 0 END), 2) AS returned_gross_value,
    ROUND(SUM(discount_amount), 2) AS total_discounts_across_all_orders
FROM order_gross;
