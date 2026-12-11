/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;
SET SERVEROUTPUT ON;

-- 1. Prove all PL/SQL objects compiled with zero errors
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, line;

-- 2. Normal & edge-case tests
DECLARE
    v_batch_id  daily_inventory.batch_id%TYPE;
    v_tx_id     sales_transactions.transaction_id%TYPE;
    v_total     sales_transactions.total_amount%TYPE;
    v_msg       VARCHAR2(4000);
    v_prev_qty  subscriptions.daily_qty%TYPE;
    v_new_qty   subscriptions.daily_qty%TYPE := 2.5;
    v_proc_cnt  NUMBER := 0;
BEGIN
    SELECT MIN(batch_id) INTO v_batch_id FROM daily_inventory WHERE available_qty >= 2;

    prc_record_sale(
        p_customer_id     => NULL,
        p_subscription_id => NULL,
        p_channel         => 'SHOP',
        p_payment_method  => 'CASH',
        p_quantity        => 1,
        p_unit_price      => 900,
        p_batch_id        => v_batch_id,
        p_transaction_id  => v_tx_id,
        p_line_total      => v_total,
        p_status_msg      => v_msg
    );
    DBMS_OUTPUT.PUT_LINE('Normal sale -> ' || v_msg || ' | Total=' || v_total);

    -- Invalid input test (negative price)
    BEGIN
        v_total := fn_calc_line_total(2, -10);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Invalid input caught -> ' || SQLERRM);
    END;
END;
/