-- Q8 [Discount Effectiveness]: Do discounted orders actually produce larger basket sizes
-- (average items per order) than full-price orders, or are they eroding profit margin?

WITH order_profit AS (
    SELECT
        o.order_id,
        o.customer_id,
        (SUM(oi.quantity * p.selling_price) - IFNULL(o.discount_amount, 0)) - SUM(oi.quantity * p.unit_cost) AS profit
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.order_id, o.customer_id, o.discount_amount
)
SELECT
    c.acquisition_channel,
    ROUND(SUM(op.profit), 2) AS lifetime_net_profit
FROM order_profit op
JOIN customers c ON op.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY lifetime_net_profit DESC;
