-- Q10 [Churn Risk Flag]: List customers who placed at least 2 completed orders in 2025
-- but have placed ZERO orders in 2026 so the CRM team can send win-back offers.

SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(CASE WHEN o.order_status = 'Completed' AND YEAR(o.order_date) = 2025 THEN 1 END) AS completed_2025,
    COUNT(CASE WHEN YEAR(o.order_date) = 2026 THEN 1 END) AS orders_2026
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING completed_2025 >= 2 AND orders_2026 = 0;
