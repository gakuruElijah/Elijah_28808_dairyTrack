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
-- 1. FOREIGN KEY & LOOKUP INDEXES (TABLESPACE dairytrack_idx)
-- ============================================================================

-- SUBSCRIPTIONS
CREATE INDEX idx_subs_customer_id
    ON subscriptions (customer_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_subs_product_id
    ON subscriptions (product_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_subs_status_dates
    ON subscriptions (status, start_date, end_date)
    TABLESPACE dairytrack_idx;

-- DAILY_INVENTORY
CREATE INDEX idx_daily_inv_supplier_id
    ON daily_inventory (supplier_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_daily_inv_product_id
    ON daily_inventory (product_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_daily_inv_intake_date
    ON daily_inventory (intake_date, quality_status)
    TABLESPACE dairytrack_idx;

-- SALES_TRANSACTIONS
CREATE INDEX idx_sales_tx_customer_id
    ON sales_transactions (customer_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_sales_tx_subscription_id
    ON sales_transactions (subscription_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_sales_tx_date_status
    ON sales_transactions (tx_date, status)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_sales_tx_channel_pay
    ON sales_transactions (channel, payment_method)
    TABLESPACE dairytrack_idx;

-- TRANSACTION_ITEMS
CREATE INDEX idx_tx_items_tx_id
    ON transaction_items (transaction_id)
    TABLESPACE dairytrack_idx;

CREATE INDEX idx_tx_items_batch_id
    ON transaction_items (batch_id)
    TABLESPACE dairytrack_idx;

-- ============================================================================
-- 2. VERIFY INDEXES IN ELIJAH_ADMIN SCHEMA
-- ============================================================================
SELECT index_name,
       table_name,
       tablespace_name,
       index_type,
       uniqueness,
       status
FROM user_indexes
ORDER BY table_name, index_name;

-- ============================================================================
-- 3. EXECUTION PLAN VERIFICATION (EXPLAIN PLAN)
-- ============================================================================
EXPLAIN PLAN FOR
SELECT st.transaction_id,
       st.tx_date,
       st.channel,
       st.payment_method,
       st.total_amount,
       ti.batch_id,
       ti.quantity,
       ti.unit_price
FROM sales_transactions st
JOIN transaction_items ti
    ON st.transaction_id = ti.transaction_id
WHERE st.tx_date >= TRUNC(SYSDATE) - 30
  AND st.status = 'COMPLETED';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);