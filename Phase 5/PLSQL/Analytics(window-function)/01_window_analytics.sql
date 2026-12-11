/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;

-- 1. Rank customers by total completed spend (RANK & DENSE_RANK)
SELECT c.full_name,
       c.customer_type,
       NVL(SUM(st.total_amount), 0) AS total_spend,
       RANK() OVER (ORDER BY NVL(SUM(st.total_amount), 0) DESC) AS spend_rank,
       DENSE_RANK() OVER (ORDER BY NVL(SUM(st.total_amount), 0) DESC) AS dense_spend_rank
FROM customers c
LEFT JOIN sales_transactions st ON c.customer_id = st.customer_id AND st.status = 'COMPLETED'
GROUP BY c.customer_id, c.full_name, c.customer_type;

-- 2. Compare daily sales to previous day's sales (LAG) & build running total (SUM OVER)
WITH daily_rev AS (
    SELECT TRUNC(tx_date) AS sales_day,
           SUM(total_amount) AS day_revenue
    FROM sales_transactions
    GROUP BY TRUNC(tx_date)
)
SELECT sales_day,
       day_revenue,
       LAG(day_revenue, 1, 0) OVER (ORDER BY sales_day) AS prev_day_revenue,
       day_revenue - LAG(day_revenue, 1, 0) OVER (ORDER BY sales_day) AS day_over_day_diff,
       SUM(day_revenue) OVER (ORDER BY sales_day ROWS UNBOUNDED PRECEDING) AS cumulative_revenue
FROM daily_rev
ORDER BY sales_day;

-- 3. Track batch opening vs available stock with LEAD comparison per product
SELECT batch_id,
       product_id,
       intake_date,
       opening_qty,
       available_qty,
       LEAD(available_qty) OVER (PARTITION BY product_id ORDER BY intake_date, batch_id) AS next_batch_avail
FROM daily_inventory
ORDER BY product_id, intake_date, batch_id;