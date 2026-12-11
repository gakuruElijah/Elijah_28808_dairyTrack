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
-- 1. FOREIGN KEY CONSTRAINTS
-- ============================================================================

-- SUBSCRIPTIONS -> CUSTOMERS, PRODUCTS
ALTER TABLE subscriptions
    ADD CONSTRAINT fk_subs_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id);

ALTER TABLE subscriptions
    ADD CONSTRAINT fk_subs_product
    FOREIGN KEY (product_id)
    REFERENCES products (product_id);

-- DAILY_INVENTORY -> SUPPLIERS, PRODUCTS
ALTER TABLE daily_inventory
    ADD CONSTRAINT fk_daily_inv_supplier
    FOREIGN KEY (supplier_id)
    REFERENCES suppliers (supplier_id)
    ON DELETE SET NULL;

ALTER TABLE daily_inventory
    ADD CONSTRAINT fk_daily_inv_product
    FOREIGN KEY (product_id)
    REFERENCES products (product_id);

-- SALES_TRANSACTIONS -> CUSTOMERS, SUBSCRIPTIONS
ALTER TABLE sales_transactions
    ADD CONSTRAINT fk_sales_tx_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id);

ALTER TABLE sales_transactions
    ADD CONSTRAINT fk_sales_tx_subscription
    FOREIGN KEY (subscription_id)
    REFERENCES subscriptions (subscription_id)
    ON DELETE SET NULL;

-- TRANSACTION_ITEMS -> SALES_TRANSACTIONS, DAILY_INVENTORY
ALTER TABLE transaction_items
    ADD CONSTRAINT fk_tx_items_transaction
    FOREIGN KEY (transaction_id)
    REFERENCES sales_transactions (transaction_id)
    ON DELETE CASCADE;

ALTER TABLE transaction_items
    ADD CONSTRAINT fk_tx_items_batch
    FOREIGN KEY (batch_id)
    REFERENCES daily_inventory (batch_id)
    ON DELETE SET NULL;

-- ============================================================================
-- 2. CHECK CONSTRAINTS
-- ============================================================================

-- SUPPLIERS
ALTER TABLE suppliers
    ADD CONSTRAINT ck_suppliers_status
    CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'));

-- PRODUCTS
ALTER TABLE products
    ADD CONSTRAINT ck_products_category
    CHECK (category IN ('FRESH_MILK', 'FERMENTED_MILK', 'YOGURT', 'CHEESE', 'BUTTER', 'OTHER'));

ALTER TABLE products
    ADD CONSTRAINT ck_products_unit_type
    CHECK (unit_type IN ('LITRE', 'ML', 'BOTTLE', 'POUCH', 'KG', 'PACK'));

ALTER TABLE products
    ADD CONSTRAINT ck_products_price
    CHECK (unit_price > 0);

ALTER TABLE products
    ADD CONSTRAINT ck_products_is_active
    CHECK (is_active IN ('Y', 'N'));

-- CUSTOMERS
ALTER TABLE customers
    ADD CONSTRAINT ck_customers_type
    CHECK (customer_type IN ('WALK_IN', 'HOME_DELIVERY', 'WHOLESALE'));

ALTER TABLE customers
    ADD CONSTRAINT ck_customers_status
    CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'));

-- SUBSCRIPTIONS
ALTER TABLE subscriptions
    ADD CONSTRAINT ck_subs_daily_qty
    CHECK (daily_qty > 0);

ALTER TABLE subscriptions
    ADD CONSTRAINT ck_subs_billing_cycle
    CHECK (billing_cycle IN ('DAILY', 'WEEKLY', 'MONTHLY'));

ALTER TABLE subscriptions
    ADD CONSTRAINT ck_subs_status
    CHECK (status IN ('ACTIVE', 'PAUSED', 'CANCELLED', 'EXPIRED'));

ALTER TABLE subscriptions
    ADD CONSTRAINT ck_subs_date_range
    CHECK (end_date IS NULL OR end_date >= start_date);

-- DAILY_INVENTORY
ALTER TABLE daily_inventory
    ADD CONSTRAINT ck_daily_inv_opening_qty
    CHECK (opening_qty > 0);

ALTER TABLE daily_inventory
    ADD CONSTRAINT ck_daily_inv_avail_qty
    CHECK (available_qty >= 0 AND available_qty <= opening_qty);

ALTER TABLE daily_inventory
    ADD CONSTRAINT ck_daily_inv_quality_status
    CHECK (quality_status IN ('PASSED', 'PENDING', 'REJECTED'));

-- SALES_TRANSACTIONS
ALTER TABLE sales_transactions
    ADD CONSTRAINT ck_sales_tx_channel
    CHECK (channel IN ('SHOP', 'HOME_DELIVERY', 'PHONE_ORDER'));

ALTER TABLE sales_transactions
    ADD CONSTRAINT ck_sales_tx_payment_method
    CHECK (payment_method IN ('CASH', 'MOBILE_MONEY', 'BANK_TRANSFER', 'CREDIT'));

ALTER TABLE sales_transactions
    ADD CONSTRAINT ck_sales_tx_total_amount
    CHECK (total_amount >= 0);

ALTER TABLE sales_transactions
    ADD CONSTRAINT ck_sales_tx_status
    CHECK (status IN ('PENDING', 'COMPLETED', 'CANCELLED', 'REFUNDED'));

-- ============================================================================
-- 3. VERIFY CONSTRAINTS IN ELIJAH_ADMIN SCHEMA
-- ============================================================================
SELECT constraint_name,
       constraint_type,
       table_name,
       status
FROM user_constraints
WHERE constraint_type IN ('P', 'U', 'R', 'C')
  AND constraint_name NOT LIKE 'SYS_%'
ORDER BY table_name, constraint_type, constraint_name;