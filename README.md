# UrbanBasket — E-Commerce SQL Analysis (MySQL 8.0+)

End-to-end entry-level Data Analyst portfolio project solving 10 business reporting problems on an e-commerce dataset (`240` orders across `4` relational tables).

## Dataset & Schema
- **`customers`**: Customer profiles, cities, acquisition channels, and signup dates.
- **`products`**: Catalog items, categories, unit costs, and selling prices.
- **`orders`**: Order-level dates, statuses (`Completed`, `Cancelled`, `Returned`), and discounts.
- **`order_items`**: Line-item bridge table linking orders, products, and quantities.

## How to Run (MySQL 8.0+)
1. Create the database:
   ```sql
   CREATE DATABASE IF NOT EXISTS urbanbasket;
   USE urbanbasket;
   ```
2. Import `urbanbasket_fresher_sql_project.sql` via MySQL Workbench (**Server → Data Import**) or CLI:
   ```bash
   mysql -u root -p urbanbasket < urbanbasket_fresher_sql_project.sql
   ```
3. Run the queries in `queries/` (Q1–Q10).

## Key Business Findings
- **Revenue Leakage (Q1):** `1,308,090.00` gross across all orders vs. `863,746.00` net realized revenue (`235,988.00` cancelled, `190,906.00` returned, `24,850.00` discounts).
- **2026 MoM Trend (Q2):** Peaked at `78,699.00` in July (`+58.82%` MoM) and rebounded to `40,816.00` in October (`+112.75%` MoM).
- **YoY Category Growth (Q3, Jan–Oct):** All four categories grew—`Electronics` (`+49.51%`), `Personal Care` (`+48.82%`), `Apparel` (`+37.25%`), and `Home & Kitchen` (`+18.07%`).
- **Margin vs. Volume (Q4):** Zero Top-5 volume products fell below a `45%` margin.
- **Return Rate Alerts (Q5, >15%):** `Personal Care` (`21.36%`), `Electronics` (`19.54%`), and `Home & Kitchen` (`19.35%`); by city, `Mumbai` (`23.53%`) and `Pune` (`21.62%`) led.
- **Retention & AOV (Q6):** Repeat buyers (50 customers, `5,165.98` AOV) vs. one-time buyers (6 customers, `5,337.33` AOV).
- **Channel ROI (Q7):** `Organic Search` generated the highest lifetime net profit (`191,597.00`).
- **Discount Effectiveness (Q8):** Discounted orders averaged `4.06` units vs. `4.48` for full-price orders.
- **Top Spenders by City (Q9):** Ranked top 2 customers per city using `DENSE_RANK()`.
- **Churn Risk (Q10):** Flagged 1 customer (`Arjun Nair`, Pune) with 2 completed orders in 2025 and 0 in 2026.

## SQL Concepts Highlighted
- Relational modeling & grain-safe joins (preventing discount double-counting)
- Multi-step CTEs & conditional aggregation (`CASE WHEN`)
- Window functions (`LAG()`, `RANK()`, `DENSE_RANK()`)
- Defensive math (`IFNULL()` / `COALESCE()`, `NULLIF()`, `ROUND()`)
