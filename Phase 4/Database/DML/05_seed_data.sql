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
-- 1. SUPPLIERS
-- ============================================================================
INSERT INTO suppliers (supplier_name, phone, sector, status, created_at)
VALUES ('Nyagatare Highland Dairy Co-op', '+250788100201', 'Nyagatare', 'ACTIVE', TRUNC(SYSDATE) - 45);

INSERT INTO suppliers (supplier_name, phone, sector, status, created_at)
VALUES ('Rwamagana Fresh Farms', '+250788100202', 'Kigali - Gasabo', 'ACTIVE', TRUNC(SYSDATE) - 30);

INSERT INTO suppliers (supplier_name, phone, sector, status, created_at)
VALUES ('Bugesera Pasture Collective', '+250788100203', 'Bugesera', 'ACTIVE', TRUNC(SYSDATE) - 20);

-- ============================================================================
-- 2. PRODUCTS
-- ============================================================================
INSERT INTO products (product_name, category, unit_type, unit_price, is_active, created_at)
VALUES ('Fresh Pasteurized Milk 1L', 'FRESH_MILK', 'LITRE', 900.00, 'Y', TRUNC(SYSDATE) - 40);

INSERT INTO products (product_name, category, unit_type, unit_price, is_active, created_at)
VALUES ('Fermented Milk (Ikivuguto) 1L', 'FERMENTED_MILK', 'LITRE', 1200.00, 'Y', TRUNC(SYSDATE) - 40);

INSERT INTO products (product_name, category, unit_type, unit_price, is_active, created_at)
VALUES ('Natural Plain Yogurt 500ml', 'YOGURT', 'PACK', 1500.00, 'Y', TRUNC(SYSDATE) - 25);

INSERT INTO products (product_name, category, unit_type, unit_price, is_active, created_at)
VALUES ('Farm Butter 250g', 'BUTTER', 'PACK', 2800.00, 'Y', TRUNC(SYSDATE) - 25);

-- ============================================================================
-- 3. CUSTOMERS (Walk-in & Monthly Home Delivery)
-- ============================================================================
INSERT INTO customers (full_name, phone, customer_type, delivery_address, status, created_at)
VALUES ('Mukamana Diane', '+250788301001', 'HOME_DELIVERY', 'Remera, Kigali - KG 11 Ave', 'ACTIVE', TRUNC(SYSDATE) - 35);

INSERT INTO customers (full_name, phone, customer_type, delivery_address, status, created_at)
VALUES ('Habimana Eric', '+250788301002', 'HOME_DELIVERY', 'Kacyiru, Kigali - KG 5 Ave', 'ACTIVE', TRUNC(SYSDATE) - 28);

INSERT INTO customers (full_name, phone, customer_type, delivery_address, status, created_at)
VALUES ('Uwimana Grace', '+250788301003', 'HOME_DELIVERY', 'Kimironko, Kigali - KG 17 St', 'ACTIVE', TRUNC(SYSDATE) - 21);

INSERT INTO customers (full_name, phone, customer_type, delivery_address, status, created_at)
VALUES ('Walk-In Counter Client 1', '+250788301004', 'WALK_IN', NULL, 'ACTIVE', TRUNC(SYSDATE) - 10);

INSERT INTO customers (full_name, phone, customer_type, delivery_address, status, created_at)
VALUES ('Kigali Corner Cafe', '+250788301005', 'WHOLESALE', 'Nyabugogo, Kigali - KN 3 Rd', 'ACTIVE', TRUNC(SYSDATE) - 18);

-- ============================================================================
-- 4. SUBSCRIPTIONS (Monthly Home-Delivery Plans)
-- ============================================================================
INSERT INTO subscriptions (customer_id, product_id, daily_qty, billing_cycle, start_date, end_date, status)
SELECT c.customer_id, p.product_id, 2.00, 'MONTHLY', TRUNC(SYSDATE) - 20, NULL, 'ACTIVE'
FROM customers c, products p
WHERE c.phone = '+250788301001'
  AND p.product_name = 'Fresh Pasteurized Milk 1L';

INSERT INTO subscriptions (customer_id, product_id, daily_qty, billing_cycle, start_date, end_date, status)
SELECT c.customer_id, p.product_id, 1.50, 'MONTHLY', TRUNC(SYSDATE) - 15, NULL, 'ACTIVE'
FROM customers c, products p
WHERE c.phone = '+250788301002'
  AND p.product_name = 'Fermented Milk (Ikivuguto) 1L';

INSERT INTO subscriptions (customer_id, product_id, daily_qty, billing_cycle, start_date, end_date, status)
SELECT c.customer_id, p.product_id, 3.00, 'MONTHLY', TRUNC(SYSDATE) - 12, NULL, 'ACTIVE'
FROM customers c, products p
WHERE c.phone = '+250788301003'
  AND p.product_name = 'Fresh Pasteurized Milk 1L';

-- ============================================================================
-- 5. DAILY_INVENTORY (Batches)
-- ============================================================================
INSERT INTO daily_inventory (supplier_id, product_id, intake_date, opening_qty, available_qty, quality_status)
SELECT s.supplier_id, p.product_id, TRUNC(SYSDATE), 120.00, 95.00, 'PASSED'
FROM suppliers s, products p
WHERE s.phone = '+250788100201'
  AND p.product_name = 'Fresh Pasteurized Milk 1L';

INSERT INTO daily_inventory (supplier_id, product_id, intake_date, opening_qty, available_qty, quality_status)
SELECT s.supplier_id, p.product_id, TRUNC(SYSDATE), 60.00, 48.50, 'PASSED'
FROM suppliers s, products p
WHERE s.phone = '+250788100202'
  AND p.product_name = 'Fermented Milk (Ikivuguto) 1L';

INSERT INTO daily_inventory (supplier_id, product_id, intake_date, opening_qty, available_qty, quality_status)
SELECT s.supplier_id, p.product_id, TRUNC(SYSDATE), 30.00, 24.00, 'PASSED'
FROM suppliers s, products p
WHERE s.phone = '+250788100203'
  AND p.product_name = 'Natural Plain Yogurt 500ml';

INSERT INTO daily_inventory (supplier_id, product_id, intake_date, opening_qty, available_qty, quality_status)
SELECT s.supplier_id, p.product_id, TRUNC(SYSDATE), 20.00, 17.00, 'PASSED'
FROM suppliers s, products p
WHERE s.phone = '+250788100202'
  AND p.product_name = 'Farm Butter 250g';

-- ============================================================================
-- 6. SALES_TRANSACTIONS & TRANSACTION_ITEMS
-- ============================================================================

-- Sale 1: Walk-in single-payment cash sale
INSERT INTO sales_transactions (customer_id, subscription_id, tx_date, channel, payment_method, total_amount, status)
SELECT c.customer_id, NULL, SYSDATE - 0.1, 'SHOP', 'CASH', 2700.00, 'COMPLETED'
FROM customers c
WHERE c.phone = '+250788301004';

INSERT INTO transaction_items (transaction_id, batch_id, quantity, unit_price)
SELECT st.transaction_id, di.batch_id, 3.00, 900.00
FROM sales_transactions st
JOIN customers c ON st.customer_id = c.customer_id
CROSS JOIN daily_inventory di
JOIN products p ON di.product_id = p.product_id
WHERE c.phone = '+250788301004'
  AND p.product_name = 'Fresh Pasteurized Milk 1L'
  AND di.intake_date = TRUNC(SYSDATE)
  AND ROWNUM = 1;

-- Sale 2: Home-delivery subscription order paid via Mobile Money
INSERT INTO sales_transactions (customer_id, subscription_id, tx_date, channel, payment_method, total_amount, status)
SELECT s.customer_id, s.subscription_id, SYSDATE - 0.05, 'HOME_DELIVERY', 'MOBILE_MONEY', 1800.00, 'COMPLETED'
FROM subscriptions s
JOIN customers c ON s.customer_id = c.customer_id
WHERE c.phone = '+250788301001'
  AND s.status = 'ACTIVE'
  AND ROWNUM = 1;

INSERT INTO transaction_items (transaction_id, batch_id, quantity, unit_price)
SELECT st.transaction_id, di.batch_id, 2.00, 900.00
FROM sales_transactions st
JOIN customers c ON st.customer_id = c.customer_id
CROSS JOIN daily_inventory di
JOIN products p ON di.product_id = p.product_id
WHERE c.phone = '+250788301001'
  AND p.product_name = 'Fresh Pasteurized Milk 1L'
  AND di.intake_date = TRUNC(SYSDATE)
  AND ROWNUM = 1;

-- Sale 3: Wholesale order paid via Bank Transfer
INSERT INTO sales_transactions (customer_id, subscription_id, tx_date, channel, payment_method, total_amount, status)
SELECT c.customer_id, NULL, SYSDATE, 'PHONE_ORDER', 'BANK_TRANSFER', 10200.00, 'COMPLETED'
FROM customers c
WHERE c.phone = '+250788301005';

INSERT INTO transaction_items (transaction_id, batch_id, quantity, unit_price)
SELECT st.transaction_id, di.batch_id, 5.00, 900.00
FROM sales_transactions st
JOIN customers c ON st.customer_id = c.customer_id
CROSS JOIN daily_inventory di
JOIN products p ON di.product_id = p.product_id
WHERE c.phone = '+250788301005'
  AND p.product_name = 'Fresh Pasteurized Milk 1L'
  AND di.intake_date = TRUNC(SYSDATE)
  AND ROWNUM = 1;

INSERT INTO transaction_items (transaction_id, batch_id, quantity, unit_price)
SELECT st.transaction_id, di.batch_id, 2.00, 2800.00
FROM sales_transactions st
JOIN customers c ON st.customer_id = c.customer_id
CROSS JOIN daily_inventory di
JOIN products p ON di.product_id = p.product_id
WHERE c.phone = '+250788301005'
  AND p.product_name = 'Farm Butter 250g'
  AND di.intake_date = TRUNC(SYSDATE)
  AND ROWNUM = 1;

COMMIT;

-- ============================================================================
-- 7. VERIFY ROW COUNTS & VIEWS
-- ============================================================================
SELECT 'SUPPLIERS' AS table_name, COUNT(*) AS row_count FROM suppliers
UNION ALL
SELECT 'PRODUCTS', COUNT(*) FROM products
UNION ALL
SELECT 'CUSTOMERS', COUNT(*) FROM customers
UNION ALL
SELECT 'SUBSCRIPTIONS', COUNT(*) FROM subscriptions
UNION ALL
SELECT 'DAILY_INVENTORY', COUNT(*) FROM daily_inventory
UNION ALL
SELECT 'SALES_TRANSACTIONS', COUNT(*) FROM sales_transactions
UNION ALL
SELECT 'TRANSACTION_ITEMS', COUNT(*) FROM transaction_items;

SELECT * FROM v_active_subscriptions;
SELECT * FROM v_daily_inventory_status;
SELECT * FROM v_daily_sales_summary;
SELECT * FROM v_customer_account_overview;
