/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;
SHOW USER;

-- 1. Least-privilege restricted role/user example (run as DBA/ADMIN as needed)
-- CREATE ROLE rl_dairytrack_clerk;
-- GRANT CREATE SESSION TO rl_dairytrack_clerk;
-- GRANT SELECT ON v_daily_sales_summary TO rl_dairytrack_clerk;
-- REVOKE INSERT, UPDATE, DELETE ON sales_transactions FROM rl_dairytrack_clerk;

-- 2. Safe parameterized lookup (prevents SQL injection vs string concatenation)
CREATE OR REPLACE PROCEDURE prc_safe_find_customer (
    p_phone     IN  customers.phone%TYPE,
    p_full_name OUT customers.full_name%TYPE,
    p_cust_type OUT customers.customer_type%TYPE
) IS
BEGIN
    -- Bind variable (:1) treats input strictly as data, never executable SQL
    EXECUTE IMMEDIATE
        'SELECT full_name, customer_type FROM customers WHERE phone = :b_phone'
    INTO p_full_name, p_cust_type
    USING p_phone;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_full_name := NULL;
        p_cust_type := NULL;
        RAISE_APPLICATION_ERROR(-20110, 'No customer found for the provided phone.');
END prc_safe_find_customer;
/