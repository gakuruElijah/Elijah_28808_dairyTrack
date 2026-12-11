/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C (c)
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;
SHOW USER;

-- ============================================================================
-- 1. ACTIVE SUBSCRIPTIONS & HOME DELIVERY SCHEDULE VIEW
-- ============================================================================
CREATE OR REPLACE VIEW v_active_subscriptions AS
SELECT s.subscription_id,
       c.customer_id,
       c.full_name        AS customer_name,
       c.phone            AS customer_phone,
       c.delivery_address,
       p.product_id,
       p.product_name,
       p.category,
       p.unit_type,
       p.unit_price,
       s.daily_qty,
       ROUND(s.daily_qty * p.unit_price, 2) AS est_daily_amount,
       s.billing_cycle,
       s.start_date,
       s.end_date,
       s.status           AS subscription_status
FROM subscriptions s
JOIN customers c
    ON s.customer_id = c.customer_id
JOIN products p
    ON s.product_id = p.product_id
WHERE s.status = 'ACTIVE'
  AND (s.end_date IS NULL OR s.end_date >= TRUNC(SYSDATE));

-- ============================================================================
-- 2. DAILY INVENTORY & BATCH AVAILABILITY VIEW
-- ============================================================================
CREATE OR REPLACE VIEW v_daily_inventory_status AS
SELECT di.batch_id,
       di.intake_date,
       di.quality_status,
       p.product_id,
       p.product_name,
       p.category,
       p.unit_type,
       di.opening_qty,
       di.available_qty,
       ROUND(di.opening_qty - di.available_qty, 2) AS sold_or_allocated_qty,
       CASE
           WHEN di.available_qty = 0 THEN 'DEPLETED'
           WHEN di.available_qty <= ROUND(di.opening_qty * 0.15, 2) THEN 'LOW_STOCK'
           ELSE 'AVAILABLE'
       END AS stock_alert_level,
       sup.supplier_id,
       sup.supplier_name,
       sup.sector         AS supplier_sector
FROM daily_inventory di
JOIN products p
    ON di.product_id = p.product_id
LEFT JOIN suppliers sup
    ON di.supplier_id = sup.supplier_id;

-- ============================================================================
-- 3. DAILY SALES & CHANNEL PERFORMANCE SUMMARY VIEW
-- ============================================================================
CREATE OR REPLACE VIEW v_daily_sales_summary AS
SELECT TRUNC(st.tx_date) AS sales_date,
       st.channel,
       st.payment_method,
       st.status,
       COUNT(DISTINCT st.transaction_id) AS transaction_count,
       COUNT(ti.item_id)               AS line_item_count,
       NVL(SUM(ti.quantity), 0)        AS total_units_sold,
       NVL(SUM(st.total_amount), 0)    AS gross_sales_amount
FROM sales_transactions st
LEFT JOIN transaction_items ti
    ON st.transaction_id = ti.transaction_id
GROUP BY TRUNC(st.tx_date),
         st.channel,
         st.payment_method,
         st.status;

-- ============================================================================
-- 4. CUSTOMER ACCOUNT & DELIVERY / PURCHASE OVERVIEW VIEW
-- ============================================================================
CREATE OR REPLACE VIEW v_customer_account_overview AS
SELECT c.customer_id,
       c.full_name,
       c.phone,
       c.customer_type,
       c.delivery_address,
       c.status AS customer_status,
       COUNT(DISTINCT s.subscription_id) AS total_subscriptions,
       COUNT(DISTINCT CASE WHEN s.status = 'ACTIVE' THEN s.subscription_id END) AS active_subscriptions,
       COUNT(DISTINCT st.transaction_id) AS total_transactions,
       NVL(SUM(CASE WHEN st.status = 'COMPLETED' THEN st.total_amount ELSE 0 END), 0) AS completed_spend
FROM customers c
LEFT JOIN subscriptions s
    ON c.customer_id = s.customer_id
LEFT JOIN sales_transactions st
    ON c.customer_id = st.customer_id
GROUP BY c.customer_id,
         c.full_name,
         c.phone,
         c.customer_type,
         c.delivery_address,
         c.status;

-- ============================================================================
-- 5. VERIFY VIEWS IN ELIJAH_ADMIN SCHEMA
-- ============================================================================
SELECT view_name,
       text_length
FROM user_views
ORDER BY view_name;

SELECT object_name,
       object_type,
       status
FROM user_objects
WHERE object_type = 'VIEW'
ORDER BY object_name;