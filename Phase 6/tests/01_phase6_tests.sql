/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;
SET SERVEROUTPUT ON;

-- Test 1: Function checks for weekday, upcoming-month holiday, and weekend
BEGIN
    DBMS_OUTPUT.PUT_LINE('Weekday check (2026-12-11): ' || fn_is_restricted_day(DATE '2026-12-11'));
    DBMS_OUTPUT.PUT_LINE('Upcoming holiday check (2027-01-01 from Dec 2026): ' || fn_is_restricted_day(DATE '2027-01-01'));
    DBMS_OUTPUT.PUT_LINE('Weekend check (2026-12-12): ' || fn_is_restricted_day(DATE '2026-12-12'));
END;
/

-- Test 2: Weekday DML blocked with clear error and logged as DENIED
BEGIN
    INSERT INTO sales_transactions (customer_id, tx_date, channel, payment_method, total_amount, status)
    VALUES (NULL, SYSDATE, 'SHOP', 'CASH', 900, 'COMPLETED');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blocked as expected: ' || SQLERRM);
END;
/

-- Test 3: SQL injection payload passed as bind value fails safely (no rows/injection)
DECLARE
    v_name VARCHAR2(120);
    v_type VARCHAR2(20);
BEGIN
    prc_safe_find_customer(''' OR ''1''=''1', v_name, v_type);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SQLi safely rejected: ' || SQLERRM);
END;
/

-- Inspect audit log entries created during tests
SELECT audit_id, db_user, table_name, operation, status, reason
FROM audit_log
ORDER BY audit_id DESC;